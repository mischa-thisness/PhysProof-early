# Reflection for session 1014

Author: Codex Pauli-Jordan worker.

The temporal cutoff needed a neighborhood of the entire closed interval, not
just values one at its endpoints. An explicit product of two smooth transitions
made that neighborhood and compact support easy to inspect. The cone boundary
was the other substantive check: using the transition's global minimum proves
its derivative vanishes on the closed zero side, so the speed estimate does not
silently discard the boundary.

The resulting interval monotonicity is now earned for the actual field energy.
A compact test gives strictly positive energy for the actual constructed cone
weight; neither the weight assumptions nor the integral are vacuous. The next
step still needs an initial-energy calculation and a genuine pointwise-vanishing
argument. I have not promoted monotonicity to finite propagation or locality.

The heuristic unused-hypothesis scanner initially missed inputs consumed by
linarith/positivity. Writing those arithmetic dependencies explicitly improved
inspectability and removed the false positives without changing the theorem
statements. The final strict guards check the resulting proofs independently
of that heuristic report.
