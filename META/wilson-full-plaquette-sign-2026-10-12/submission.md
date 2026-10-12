# Full-action aggregate plaquette sign

This worker proves a strict aggregate sign under the actual full Wilson law on
the SU(2), four-dimensional, side-four periodic lattice. Every expectation in
the sum uses the same full action, containing 1536 genuine plaquettes.

The source commit is `1f972dfc3b405dd6e5ca39adf886627b5fc96658`, signed by the
configured author and committer `mischa <github+mischa@thisness.us>`. The registry
submission binds the subsequent signed evidence tip. The exact reviewed source
SHA256 is `8e7e40e4a220625c02d15ee0128f1c382028adbd1d4097e78e8ddf1771eed5e8`.

## Result and premises

Write A(β) for the finite sum of `plaqExpectation P β p` over the full family
`P = torusPlaquettes 4 4`, with rank 2. `fullPlaquetteReading_strictMono` proves
A strictly increasing on all real couplings. `fullPlaquetteReading_zero` proves
A(0) = 0 from the actual tuple geometry and the center-flip Haar identity.
Consequently `fullPlaquetteReading_pos`, `fullPlaquetteReading_neg`, and
`fullPlaquetteReading_eq_zero_iff` give the exact sign and zero characterization.
The two existential theorems produce at least one actual positive summand for
β > 0, or negative summand for β < 0, under this full-action law.

For arbitrary finite action families and rank, `meanAction_eq_card_sub_aggregate`
proves Eβ[action] = card(P) − A(β), after genuine integrability is supplied to the
finite-sum exchange. `hasDerivAt_aggregate` gives derivative +Varβ(action).
Full-action strictness follows from the preceding, independently proved
`fourAction_response_neg`, whose strict variance uses a nonconstant actual action.
Neither the Haar baseline nor the sign is assumed as a premise.

The geometry proof isolates tuple slot zero from the other three links using
distinct coordinate directions and a nontrivial one-step shift in ZMod 4. It
uses no enumeration of the whole plaquette family. Inline controls check the
1536 count, β = ±1/320, a positive existential at 1/320, failure of strict positive
sign at β = 0, and failure of generic strictness for the empty action family.

## Exact validation

All five attempts ran the exact command:

```sh
bash scripts/lake-build.sh PhysProof.Physics.QFT.Constructive.WilsonFullPlaquetteSign
```

Each command receipt records the private working directory, explicit worker and
investigation identity, `PHYSPROOF_SESSION_ID=951`, absent `SESSION_ID`, and
`LAKE_NO_EMIT=1`. Exits were 1, 1, 1, 1, 0. Attempt 05 actually built this new
module in 1.8 seconds and completed 3367 jobs. It has no warning or error from
the new module. Existing predecessor warnings in replayed logs remain visible.
All five no-sorry guards, thirteen pure-kernel guards, and three printed axiom
closures pass; the latter contain exactly `propext`, `Classical.choice`, and
`Quot.sound`. No `sorry`, `native_decide`, or raised proof limits were introduced.

`validation.json` binds every exact source snapshot, command/environment receipt,
target, exit, complete raw-log hash, and deterministic lossless gzip log. Both
wrapper logs and console logs are retained in compressed form. Original raw
copies are additionally preserved in the worktree Git administrative build-history
directory. The final source equals the successful snapshot and signed source blob.
The final raw log SHA256 is
`a86ac73a24ef8506a9a7b9d50867a3f5e2329a00ba6dea36e32dced6a7eb34f5`.
The final gzip SHA256 is
`de16d73db9c4d15d1e3cfcb0e81e2ff1d17a0f3b76e3c80f5b929ff633a40f4b`.

The failed attempts exposed only elaboration issues. Repairs made rank and lambda
shapes explicit, normalized a derivative expression, used a tiny typed ZMod
inequality, transported membership through a generic private torus helper, and
used the existing binomial coefficient formula. All original public statements
and guard commands were preserved. No recursion or heartbeat limit was raised.

Normal source-commit hooks and signing passed. The generated sorry-catalogue
hook emitted its ordinary unstaged-catalogue warning and did not modify that
unowned file. The source whitespace check passed. This is a target build, not a
new full-library build or environment replay.

## Ownership, dependency and remaining work

Task `wilson-full-plaquette-sign-2026-10-12` owns exactly the new module and this
META directory in `codex/wilson-full-plaquette-sign`. Its exact fresh origin/main
base is `f35038c04e984a9bef4e07126c72431504142364`; that revision already contains
the reviewed response and finite-torus geometry needed here. The recorded source
dependency is `wilson-gibbs-response-2026-10-12`. The private cache was copied from
canonical revision `a52010dfe106cd1dda8b562020b9b478793b167d` only after all 718
inherited Lean source bytes and the six recorded build/setup inputs matched.
Independent inodes and a nonsymlink private cache are recorded; no artifact was
copied back to canonical.

No existing theorem signature, root import, global store, journal, road, or
public-number record was changed. The integrator should add:

```lean
import PhysProof.Physics.QFT.Constructive.WilsonFullPlaquetteSign
```

The exact target must then receive the integrator's normal combined full build,
canonical verification, and publication workflow. The worker has released the
compiler lane and preserves its branch and worktree.

A positive finite sum does not prove that every summand is positive or identify
a particular positive plaquette. Translation/plane symmetry is not supplied here.
This unit makes no general rectangle-positivity claim, does not close or edit the
M1 interface, and supplies no volume-uniform, continuum, mixing, or mass-gap
conclusion. New experiment counts are not claimed. Submission, integration, and
public availability remain distinct.
