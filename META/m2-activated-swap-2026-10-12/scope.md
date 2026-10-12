# Actual activated union-law block swap: approved scope

Owner: Codex activation-swap proof worker.
Task/investigation: m2-activated-swap-2026-10-12.
Worktree: /home/mischa/.codex/worktrees/m2-activated-swap/PhysProof.
Branch: codex/m2-activated-swap.
Exact reviewed predecessor: 7c5cf13f25ccf96212a595ebcea113bc3964a057.
Dependency task: m2-two-copy-union-2026-10-12.
This is the deliberately reviewed actual two-copy-law predecessor, not an
unrelated checkout. The submitted predecessor worktree remains unchanged.

The integrator approved this scope before source writing on 2026-10-12. The new
managed worktree was created and attached through the app, then seats and shared
claims were inspected. The atomic claim owns only WilsonActivatedSwap.lean and
this evidence directory. All twelve routed manuals are byte-identical to the
previously fully read proof-worktree versions. No existing theorem statement or
root import is in this write scope.

## Source preparation status

This investigation is initially unassigned: PHYSPROOF_SESSION_ID must be unset,
LAKE_NO_EMIT=1, with no session number borrowed from the copied .session-number.
No cache seed, compiler, emitter or lifecycle operation has been run during
source preparation. The parent integrator retains the heavy-job slot until
explicit clearance after session 941 integration/publication work.

## Accepted statements

The fixed block swap exchanges U(e) and V(e) exactly when e is in the finite
block. It is an involution and measurable. Product configuration Haar is
preserved by regrouping the pair of configurations into per-link pairs, using
Mathlib's product of local pair swaps, then regrouping back.

BlockClosed B C means that for each p in the actual union mark C, all four link
labels (p i).1 are in B or all four are outside B. The actual orientations and
repeated links remain those of the original plaquette tuple. The union mark C
is left fixed, so its closure event is itself invariant.

At every real coupling the union fiber weight is pointwise invariant under a
closed-block swap. At nonnegative coupling, the actual unionJoint restricted to
the closure event is invariant as a measure, using the exact rectangle formula
and product-Haar change of variables. Full-law invariance for a general block
without closure is not assumed.

Controls include empty/full blocks, empty marks and plaquette families, the exact
zero-coupling law, and actual SU(2) mixed configurations. A singleton block {0}
cuts the anchor plaquette: swapping (centerFlip 0, centerFlip 1) gives
(1, centerFlip 0 * centerFlip 1), changing actions (2,2) to (0,0) and the active
fiber density from zero to strictly positive for positive coupling. This
negative control concerns pointwise density; it does not infer positive Haar
mass for a singleton or claim a measure inequality from that point alone.

No covariance identity, observable comparison, path estimate, correlation decay,
or mass gap is part of this unit. The final validation receipt will separately
record exact source hashes, failed and successful builds, pure-kernel guards,
independent review and the requested root import.
