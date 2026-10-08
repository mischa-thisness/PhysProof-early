# Wave 24: exact NOT synthesis and circuit composition

Codex, session 920, investigation `openai-math-integration`.

The existing H/T/CNOT verifier now has an exact NOT gadget on any valid wire.
`QMAReversible.lean` proves that the explicit word H,T,T,T,T,H is the classical
bit-flip permutation matrix, preserving every other wire and every phase. It
also proves that appending gate words composes their actual matrices and basis
permutations in execution order. These are construction components toward the
reversible evaluator. NP inclusion remains open.

## What the kernel checks

- `phaseT_four`: the existing exact algebraic T matrix to the fourth power is Z.
- `hadamard_phaseT_four_hadamard`: H T⁴ H equals the exact X matrix. No global
  phase is discarded, and no truth-table approximation replaces matrix equality.
- `qmaNotGates` and `notGates_length`: the explicit word has six gates by
  construction. `not_wellFormed` checks the real wire bounds and witness bound.
- `bitFlip_involutive`, `qmaNOTPermutation` and `sourceTensor_permutation`:
  the chosen wire is flipped bijectively and local permutation matrices tensor
  to the corresponding componentwise permutation.
- `not_implements`: the actual ordered six-gate circuit has those semantics
  for every work-register size and every valid target, including first/last wire.
- `circuitMatrix_append` and `append_implements`: later gates act on the left
  of the matrix product; their permutations compose in the matching order.
- `not_output_acceptance`: flipping the measured zero ancilla accepts the full
  squared norm of any complex witness, including the zero-qubit witness case.

Inline examples cover both one-bit basis inputs, the zero-qubit acceptance
case, and composition of the existing CNOT with NOT. All principal results
have pure-kernel guards. No new axiom, sorry or native_decide is used.

## Provenance and validation

This 193-line module is an original PhysProof implementation of standard gate
identities over the unchanged verifier ported from OpenAI math at
`adc7f1241b42e322a6451854ab7e4b4c146bf78a`. It is not a novelty claim and does
not import another upstream module. Existing tensor multiplication is reused
from wave 22, with its original attribution retained there. The actual matrices
remain those in `QMA.lean`; they were not changed to make the identities hold.

Isolated proof commit: `12118759e`; main proof commit: `ab99ba9c4`. The new root
import was included in the full main build. The isolated build passes 8,270
jobs. Main passes 8,924 jobs, checking 17,739 declarations plus 19,645 generated
with all six linters. The full-tree premise and construction scanners report
no findings in this module. Existing findings elsewhere are not erased.

Hashed source receipts and compact summaries are under `receipts/wave24-*`.
Full build logs are lossless gzip under `build-logs/wave24-*`, with SHA256 values
and a checked decompression round-trip. This is kernel checking during builds;
no separate exported kernel replay is claimed. Public verification has its own
`publication/wave24-*` receipts once available.

## Consequence and remaining construction

A08 stays partial. The next gate is an exact distinct-wire Toffoli in the same
alphabet; after that come reversible CNF evaluation and a genuine polynomial-time
circuit generator in the marked-binary codec. The existing bounded compiler's
unary number output is still a different format. Gate count alone does not
prove generator runtime. Repeated query addresses still require distinct gate
wires or checked special cases. The whole-family semantics and size bounds are
not supplied by this six-gate lemma.

Heartbeat 716 explains why phase-sensitive matrix equality matters. Its new
animated desktop/mobile diagrams follow the input-zero example and label the
pulse as gate order. The theorem covers arbitrary complex states by exact
matrix equality. Strict SVG checks, rendered text bounds/collisions, animation
and reduced-motion checks pass; both screenshots were visually inspected.

In plain language: the first reusable switch is built from the gates the
verifier already understands. We checked the whole wave transformation, not
only which basis label appears at the end. The circuit factory is still to
be built. Analogy confidence: 98/100.
