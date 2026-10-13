# Universal cloning optimum: worker handoff

The universal qubit 1-to-2 cloning ceiling is now derived over every CPTP
channel, with an explicit CPTP channel that attains the bound. Every pure input
has both clone fidelities exactly 5/6 for this witness. The upper bound assumes
neither covariance nor output symmetry. Experimental agreement remains an
encoded interval comparison; the three original experiment records, measurements,
uncertainties, accepted bands and existing theorem signatures are preserved.
There are no new experiments.

Task: `cloning-validation-optimality-2026-10-13`.
Branch: `codex/cloning-validation-optimality`.
Base: `f965fdf8438e21d9178a0a6d2ea298c49b904fdf`.
Signed source commit: `358a42e126e1ef930db26934008f94456349d6dc`.
Original source author: **Codex cloning derivation worker**.
Evidence and handoff author: **Codex cloning closeout worker**, agent
`/root/cloning_closeout`, explicitly assigned by the batch coordinator after the
original agent repeatedly disconnected. The original signed source and strategy
record are preserved unchanged.

This is a continuation of the same task in the recorded worktree and role.
The coordinator confirmed continuation with the existing claim after inspection
showed that `coordination.py handoff` requires another worktree. Normal claim
check and renewal were used; no handoff was falsely recorded, no token was
published and no registry bypass was introduced. No session number is assigned.

Owned paths are:

- `PhysProof/Physics/Quantum/UniversalCloningBound.lean`
- `PhysProof/Physics/Quantum/CloningOptimality.lean`
- `PhysProof/Validation/QuantumCloningTest.lean`
- `META/experimental-derivations-2026-10-13/cloning/`

`UniversalCloningBound` uses the dependency's actual CPTP/Choi vocabulary.
It averages both clone scores over six Pauli eigenstates, including the complex
Y eigenstates. An exact positive-semidefinite dual certificate bounds the Choi
pairing by 5/6. A positive Choi construction supplies the sharp Bužek-Hillery
channel. `universal_cloning_optimal` packages the unrestricted upper bound with
the concrete witness, and new validation bridges connect that theorem to the
existing rounded benchmark and Lamas-Linares interval. The previous kinematic
substrate and achievability theorems remain intact.

The targeted wrapper command was:

```sh
LAKE_NO_EMIT=1 bash scripts/lake-build.sh \
  PhysProof.Physics.Quantum.UniversalCloningBound \
  PhysProof.Physics.Quantum.CloningOptimality \
  PhysProof.Validation.QuantumCloningTest
```

The retained log ends `Build completed successfully (8317 jobs).`
The wrapper status records exit 0 and unchanged inputs, from
2026-10-13T16:05:14Z through 16:06:12Z. The build preceded the source commit,
so its recorded HEAD is the base with dirty source inputs. Its source fingerprint
matches all 723 inputs reconstructed from the exact signed source commit and
all current inputs. This is source-bound local cached elaboration. It is not a
fresh public bootstrap, hosted CI, independent kernel replay or full-project
build. Historical fingerprint coverage and separately observed toolchain and
dependency revisions are stated precisely in the receipt.

Evidence:

- [Build receipt](build-receipt.json): exact source/tree, toolchain and manifest
  hashes, dependency revisions, source fingerprints, author attribution and limits.
- [Original build status](build-status.json): original pre/post fingerprint and exit.
- [Original targeted log](targeted-build.log): SHA-256
  `1117ec7fc2a8afc8033dabe8a0374912443a10503a31c2eee102e0d07b23a58e`.
- [Closeout checks](closeout-checks.json): valid source signature, clean diff,
  no widened validation bounds and three byte-identical experiment blocks.
- [Original proof strategy](strategy.md): unchanged source-author account.

The printed axiom closure of `universal_cloning_optimal` is exactly
`[propext, Classical.choice, Quot.sound]`. Compile-time `assert_pure_kernel`
guards cover the Choi facts, finite-state bound, explicit witness, sharp optimum
and four new validation bridges. Imported dependency warnings remain visible in
the log; none create a `sorryAx` dependency in these guarded declarations.

The independent read-only reviewer `/root/validation_inventory` accepted the
mathematical source at the signed source SHA and independently reconstructed the
same 723-input build fingerprint and log hash. The registry submission pins the
later signed evidence commit and each submitted evidence blob; the receipt names
the earlier source commit to avoid self-reference.

The designated integrator should take the exact submitted evidence SHA, preserve
both signed commits, check the combined source, run the full wrapper build and
relevant honesty/smoke checks, regenerate canonical stores, and close the claim
only after verified landing. Root module imports and canonical reports remain
integrator-owned. This worker neither advances main nor publishes. General
1-to-N and phase-covariant optimality remain outside this result, and measured
interval agreement does not independently establish an apparatus's channel model.
