# Wilson link-reflection handoff — session 954

The nine Stage B modules prove scalar and matrix reflection positivity for the actual normalized Wilson law in doubled half-link coordinates. Together with Stage A they establish, for SU(2) on the four-dimensional side-four torus, distinct directions and every I,J <= 4 at beta > 0:

    W(1,1)^(I*J) <= W(I,J), and 0 < W(I,J).

This includes 3x3. The result does not cover arbitrary lattice sizes, infinite volume, continuum Yang–Mills, or a mass gap.

## Evidence

Source-complete revision: `38ce4c9a0827db56744bcc480d6885bd66e0382a`. The final two source modules were committed as `7d203311f`; history-preserving merges retain exact submitted geometry/Haar and kernel/pairing/interaction commits. All nine modules have 238 strict kernel guards. Every guarded closure is limited to `propext`, `Classical.choice`, and `Quot.sound`.

`validation.json` binds nine source hashes, all 736 Lean source inputs, compressed complete logs and the successful full-wrapper receipt. The explicit new-chain target passed 3395 jobs; the unchanged project root passed 9036 jobs. The final two modules have zero warnings; dependency replay warnings remain. Root import integration is a separate next step. Existing dependencies were cached; this is local compilation, not independent clean-room replay.

The independent reviewer read all final source and logs and accepted original-law normalization, both cuts and direction orders, internal support, matrix Cauchy–Schwarz, odd-height geometry, zero-case arithmetic, direction swap and scope. Concrete controls cover nonconstant observables, normalized unit pairing, zero coupling and a deliberately missing strict-coupling premise.

Honesty scans found no conditional form, tautology, direct axiom discharge or exfalso-vacuity. Six low-confidence lexical unused-hypothesis reports were reviewed: interval_cases uses the extent bound, positivity uses nonnegative coupling, omega uses support bounds and linarith uses signed-coupling premises. No premises were removed.

## Integration

The original `rectangleLoop`, `wilsonGibbs`, `wilsonW` and infinite-volume `WilsonLoopExpectation` interfaces are unchanged. Add `import PhysProof.Physics.QFT.Constructive.WilsonLinkReflectionBounds` to the canonical root, together with separately reviewed experimental imports. Run a combined full wrapper build and canonical reports, integrity and dashboard checks before advancing main. Close only exact submitted ancestors through the shared registry.

Mischa’s direct instruction in the “Finish experimental validations” chat assigned coordinated publication through “Choose a work topic”; this coordinator now owns the accepted combined batch. Its exact dashboard candidate is pending. Preserve concurrent canonical dirty work and unrelated claims. Source push, main integration and public code/data readback remain distinct outcomes; none is inferred from this local proof receipt.
