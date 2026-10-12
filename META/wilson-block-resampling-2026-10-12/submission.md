# Actual reversible Wilson block resampling

Task: `wilson-block-resampling-2026-10-12`.
Owner: Codex block-resampling proof worker.
Branch: `codex/wilson-block-resampling`.

The operator replaces the links in a fixed finite block B by fresh link values
and weights the resulting actual action while holding the outside fixed. Its
auxiliary fiber law is a proved normalized Gibbs probability on the fresh
configuration V; the updated configuration is `replaceBlock B U V`. The
operator, rather than the auxiliary V-law alone, therefore retains the outside.

The new module proves a positive fiber partition function, preservation of
constants and positivity, measurable/bounded output with genuine integrability,
detailed balance for bounded measurable observables under the existing Wilson
law, stationarity, and same-block idempotence. Every real beta is allowed.
The proof of detailed balance uses the actual pair-Haar block swap and
transports the fiber normalizer explicitly. A compactness bound on the action
gives a uniform positive lower bound on that normalizer; its bounded reciprocal
makes the pair integrand genuinely integrable before applying Fubini. The
global Wilson partition factor is retained.

The empty block acts as identity. The full block gives the actual Wilson
expectation, with an actual four-dimensional open path having mean zero and
positive variance at beta 1/320. A proper four-link origin-plaquette block with
singleton action gives positive weighted plaquette mean for beta > 0, while
plain Haar replacement gives zero. That particular test has all its action
support inside B and is boundary-independent. A separate one-link cut-block
control gives action values 0 and 2 after an outside center flip; it makes no
claim that these values alone prove different normalized fiber laws.

This is a finite-volume operator result. No bundled Mathlib Markov kernel,
conditional-expectation identification, chain convergence, infinite-volume
limit, continuum result or M1 interface repair is claimed. Optional fiber
response was deferred; it is not part of this unit's acceptance.

The reviewed predecessor is `45999ba5a338cb771087a2e805d04bf7dc284a68`, explicitly
approved for the actual full-block open-path mean/variance consumer. Only the
new module and this META folder were authored. Existing source signatures,
root imports, road records and canonical lifecycle files were preserved.
The integrator should add:

```lean
import PhysProof.Physics.QFT.Constructive.WilsonBlockResampling
```

Final source SHA256:
`cbf66b6697a07ede9bec2c0273b0f65e2423171bf8bb249b95feb27ae5458ba4`.
The source equals the final compilation snapshot. The registry submission
binds the final signed source/evidence tip; source-commit identity is recorded
in validation.json after normal hooks and signing.

Claim creation and initial preparation were assigned session 944. After the
coordinator actually reserved 945, later draft completion, reviews, private
cache setup and all four builds were attributed to 945. Earlier actions are
not relabeled. Every build uses `PHYSPROOF_SESSION_ID=945`, `SESSION_ID` unset,
and `LAKE_NO_EMIT=1`.

Validation command:

```sh
bash scripts/lake-build.sh PhysProof.Physics.QFT.Constructive.WilsonBlockResampling
```

The four attempts exited 1, 1, 0, 0. Attempt 01 found the missing direct
ActivatedSwap import and several inference/function-equality issues; attempt
02 reduced these to explicit function equality, product-probability and
membership-coercion annotations. Attempt 03 passed with one unused helper
hypothesis warning; attempt 04 renamed that binder while retaining the same
hypothesis. No core statement was weakened. Pure configuration helper lemmas
no longer carry unused finite-type hypotheses.

Final build: 3381 jobs, actual new module 2.4 seconds, no own warnings/errors.
Seven no-sorry and thirty-one pure-kernel guards pass. Four printed closures
contain only `propext`, `Classical.choice`, and `Quot.sound`. Complete raw logs
include existing dependency warnings and all failed diagnostics. The exact
snapshots, command environments, exit sidecars, lossless compressed logs and
full console outputs are bound by validation.json.

Final raw log SHA256:
`b21fedc97a1c23b336fb68f493f4f9369180ac028278355793e25aacb970ce48`.
Final gzip log SHA256:
`411f84b92f3fda41e3d5c488cc6cca515fdd5df0686a6357d09956114acd5528`.
The compiler slot was released after the final pass. Target validation,
worker branch push, registry submission, full integration and publication
are separate stages; the integrator owns the latter two.

Reflection: normalizer transport and uniform reciprocal control are the
essential analytic obligations. The proper-block test detects accidental Haar
averaging, while the separate cut-block test prevents disguising all fibers
as boundary-independent. Idempotence follows from the same retained outside
configuration for every replacement, not from replacing the entire lattice.

Independent final review by Codex /root/startup_review: PASS for the full
source mathematics and all four source-bound attempts, complete compressed
and decompressed log/console hashes, inputs, environments, exits, guards and
axiom closures. The requested wording correction from finite-space to
finite-volume was applied; SU(N) configurations form a continuous space.
Redundant raw logs were removed only after exact gzip decompression equality
was verified. The complete logs and console outputs remain in the committed
lossless gzip files. No reviewer compilation, cache action or source edit occurred.
