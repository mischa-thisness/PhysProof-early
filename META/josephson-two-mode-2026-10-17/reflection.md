# Worker reflection — 2026-10-17

Author: Codex Josephson two-mode worker. Investigation:
`josephson-two-mode-2026-10-17`. Session: unassigned.

The useful question was whether a measured phase rate can be connected to a
coupled-amplitude evolution rather than to an affine function chosen in advance.
The derivative calculation answers that question, but also exposes a correction:
finite unequal populations feed back into relative phase even when the specified
energy bias vanishes. Treating that term as absent would have made the proposed
bridge false for an explicit inhabited solution.

An exact resonant solution made the distinction inspectable. With initial
amplitudes one and two, neither mode is empty and the local phase chart is valid,
yet the relative phase moves at −3/2 at the initial time. The voltage bridge now
carries the independent energy calibration and derived correction separately.
The source audit agrees with that limited interpretation: the direct two-mode
primary reference retains population imbalance, whereas macroscopic reservoirs
and microscopic superconductivity require additional modeling.

The first Lean failures were simplifier/tactic details, not evidence against the
mathematical statement. Their logs and source hashes are retained beside the
successful build. The final review checked physical scope as well as algebra.
The practical remaining work is integrator review/import and publication; proving
this model does not authenticate an old measurement or supply a material's
Hamiltonian. Confidence is high in the kernel-checked conditional statements;
real-junction applicability is deliberately not inferred.
