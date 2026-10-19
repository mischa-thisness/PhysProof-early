# Encoded integer and rational arithmetic

The new module proves primitive-recursive integer arithmetic and computable rational numerator/denominator projections under the existing Mathlib instances. The arithmetic is supporting infrastructure for the finite-lattice decision theorem; no existing axiom is retired in this submission.

- Author: Codex encoded arithmetic worker, GPT-6.
- Investigation: axiom-encoded-integer-rational-2026-10-18; no assigned session.
- Base: fetched origin/main 3aecebab5513f1cbebc199eb30ebd2efe37c6e10.
- Branch: codex/axiom-encoded-integer-rational-2026-10-18.
- Owned source: PhysProof/Foundations/ComputableAnalysis/EncodedIntegerRational.lean.
- Owned evidence: this directory.
- Source SHA256: dfea1e7c846973287a41856b4053b3e4c2f35fc4cbdda2072cb8621767c2cf14.
- Recorded at: 2026-10-19T01:43:50.120444+00:00.

## Mathematical interface

Namespace `PhysProof.EncodedIntegerRational` exports `primrec_int_ofNat`, `primrec_int_negSucc`, `primrec_int_natAbs`, `primrec_int_nonneg`, `primrec_int_toNat`, `primrec_int_subNatNat`, `primrec_int_neg`, `primrec_int_add`, `primrec_int_sub`, `primrec_int_mul`, and `primrec_int_le`. It also proves `primrec_nat_dvd`, `primrec_nat_gcd`, and `primrec_nat_coprime`.

The rational headline is exactly `computable_rat_num : Computable Rat.num` and `computable_rat_den : Computable Rat.den`; `computable_rat_parts` retrieves both. These use the existing global `Primcodable` instance. `rawRatCode` names the older `Rat.instEncodable` encoding explicitly, while `encode_rat_eq_rank` proves by definitional equality that the actual `Primcodable` code is the rank of that raw code among valid reduced fractions. Validity is primitive recursive using gcd. A partial-recursive search finds the valid raw code with the given rank; existence follows from the input rational's record and uniqueness from the actual encoding's injectivity. This makes the search total, without pretending that direct projections of the ranked natural code are numerator and denominator.

No new global rational/integer encoding, axiom, opaque constant, or admitted proof was introduced. The only new instance is decidability of the explicitly defined raw-code validity predicate. Existing source files, target statements, descriptor definitions, lifecycle data, and canonical reports are untouched.

## Checks and preserved failures

`build15.log` is the final successful wrapper build: 929 jobs, exit 0, all inline pure-kernel guards. The printed axiom closures of both rational projection theorems are exactly `propext`, `Classical.choice`, and `Quot.sound`. Integer signs and zero, reduced negative rationals and zero, invalid unreduced raw codes and zero denominators, and a composed rational numerator-times-denominator computation have concrete controls.

The command was:

```sh
env -u PHYSPROOF_SESSION_ID PHYSPROOF_AGENT='Codex encoded arithmetic worker' PHYSPROOF_INVESTIGATION_ID=axiom-encoded-integer-rational-2026-10-18 LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof.Foundations.ComputableAnalysis.EncodedIntegerRational
```

The worker uses a private writable COW `.lake` cache. Cached replay output can retain historical canonical command paths; the final newly compiled module's command uses this worktree and its private paths. This is a targeted local build, not clean kernel replay, whole-project integration, hosted CI, or publication.

All prior build logs 01–14 remain. Build05 first checked integer arithmetic and gcd; build10 first checked the rational projection interface. The intervening failures were elaboration, instance transport, import naming, and concrete-control normalization repairs; no failed result is presented as passed.

The four scoped honesty scans in `scan-receipt.json` read an exact copy of this one source module and do not regenerate canonical reports. Each reports zero findings. Independent physics-agent review found no mathematical or encoding issue; see `independent-review.md`.

## Reflection and remaining work

The material change in understanding was that rational encoding is ranked, despite the nearby raw fraction codec. An apparent one-line projection proof would have silently targeted the wrong representation. Proving the rank identity and using total effective search made the representation boundary explicit.

Next is a separate claimed Gaussian-integer matrix layer: computable finite determinant and Hermiticity tests. The finite-lattice axiom still needs its matrix assembly bridge, explicit spectral separation and a finite threshold decision argument. The six-retirement combined candidate remains untouched.

In plain language, a rational number has a numerator-and-denominator record and a catalogue number. This proof supplies an effective lookup between the two. Confidence: 90/100. The catalogue is infinite, and this argument proves termination rather than a practical running-time estimate.

## Fixed source checkpoint

The checked source and initial evidence were committed with normal hooks and GPG signing as a265d71c642dd272bf9a9de658526cdc3625af2f and pushed to the worker branch. The subsequent commit changes evidence only and records the final independent review; the source hash and build15 remain identical. Neither commit is a main integration or a publication.
