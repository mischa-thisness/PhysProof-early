# Session 026 — 2026-03-15

## Goal
Set up PhysProof dev environment on Legion (CachyOS, 64GB RAM). Fix antiFundamentalRepSU.map_mul' sorry. Prove easy sorrys.

## What we advanced
- `antiFundamentalRepSU.map_mul'` + `map_one'` (Representations.lean) — fixed definition from conjTranspose (anti-homomorphism) to entry-wise conjugation via `starRingEnd ℂ` (homomorphism). Added `suConjAction` helper. Key: `(starRingEnd ℂ).mapMatrix.map_mul` + `Matrix.mulVec_mulVec`.
- `UnboundedOperator.IsGroundState` (CorrelationDecay.lean) — filled in definition: Omega in domain, Ham Omega = 0, norm 1.
- `spectral_gap_dichotomy` (CorrelationDecay.lean) — classical logic `by_cases` on existence of mass gap.
- `euclideanTimeReflection_involutive` (ReflectionPositivity.lean) — `ext i; simp [euclideanTimeReflection, EuclideanSpace.equiv]; split_ifs; simp [neg_neg]`.

## What I advanced but didn't complete
- SpectralMeasure.lean `integralBounded` — read and analyzed, Hard difficulty, needs simple function approximation infrastructure. Not attempted.
- Spectrum.lean `resolventSet_isOpen` sorry — needs closed graph theorem (operator closedness assumption missing). Not attempted.

## Files modified
- `PhysProof/Algebra/LieGroup/Representations.lean` — fixed antiFundamentalRepSU definition + proofs, added suConjAction helper
- `PhysProof/Analysis/SpectralGap/CorrelationDecay.lean` — defined IsGroundState, proved spectral_gap_dichotomy
- `PhysProof/Analysis/FunctionalIntegral/ReflectionPositivity.lean` — proved euclideanTimeReflection_involutive
- `scripts/push-dashboard.sh` — fixed payload encoding bug (shell variable → temp file for large JSON)

## Sorry status changes
- `antiFundamentalRepSU.map_mul'` open → done
- `antiFundamentalRepSU.map_one'` open → done (new definition needed new proof)
- `UnboundedOperator.IsGroundState` open → done
- `spectral_gap_dichotomy` open → done
- `euclideanTimeReflection_involutive` open → done
- Total: 192 → 188 open, 61 → 65 done

## What worked / what didn't
- **Worked:** Defining `suConjAction` helper mirroring `suAction` pattern — `simp` handles the proof identically to `fundamentalRepSU`
- **Worked:** Entry-wise conjugation via `starRingEnd ℂ` is the correct physics for anti-fundamental rep. `RingHom.mapMatrix.map_mul` provides multiplicativity for free.
- **Didn't work:** Initial conjTranspose-based definition is an anti-homomorphism — `map_mul'` is provably false, not just hard.
- **Didn't work:** `EuclideanSpace.equiv` simp lemmas — `LinearIsometryEquiv.symm_apply_eq` doesn't exist; need `simp [EuclideanSpace.equiv]` to unfold directly.

## Formalization insights
- The anti-fundamental rep uses `conj(A)` (entry-wise conjugation), NOT `A†` (conjugate transpose). The double reversal (conj then transpose) is what makes `A†` an anti-homomorphism.
- `EuclideanSpace` is `WithLp 2 (ι → ℝ)` and `EuclideanSpace.equiv` is the `WithLp` equivalence. For proofs, unfold with `simp [EuclideanSpace.equiv]` rather than searching for named simp lemmas.
- Forgejo SSH: hostname `zima-forgejo.thisness.us` resolves to Proxmox host (192.168.8.121), not Forgejo container (192.168.8.126). Use LAN IP directly in SSH config.
- `push-dashboard.sh` fails silently when payload contains characters outside shell variable range. Always use temp files for large JSON payloads to curl.

## In plain language
The headline fix was about building the right kind of mirror-image for a set of stackable moves (matrices). Think of choreography where "do move A, then move B" is itself a move. A good mirror-partner reflects each gesture on its own, so the mirror of "A then B" is still "mirror-A then mirror-B" — same order, choreography preserved (this is entry-wise conjugation, a homomorphism). The earlier broken attempt used a mirror that also swapped everyone's left-and-right roles (conjugate transpose): fine for a single move, but it secretly runs any two-step combo backwards, so "A then B" comes out as "B then A" — which is why the promise that the mirror respects stacking was provably false, not merely hard. The session also nailed down a vacuum state (a resting position with zero energy and unit length), a plain either-there-is-a-gap-or-there-isn't case split, and a check that reflecting time twice lands you exactly back where you started.
Analogy confidence: 76/100

## What should happen next
1. Continue critical path: SpectralMeasure.lean `integralBounded` (PVM bridge bottleneck)
2. Prove easy condensed matter sorrys: `BravaisLattice.position`, `hasIndirectBandGap`, `TightBindingHamiltonian` instances
3. Fix Spectrum.lean `resolventSet_isOpen` — may need adding `IsClosed` hypothesis and invoking closed graph theorem
4. Re-run `/analyze sorry.db` comparison
