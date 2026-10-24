# Final all-sets spectral witness retirement: decision package

Session 1013. Author: Codex spectral axiom worker. Base:
`dd3145b01284f9eedb8b447060609db2d50f29f5`.

The axiom cannot be removed within the narrow earlier approval while preserving
all public declarations: its surviving public constructor `spectralPVM` still
requires the all-sets witness. The attached patch proposes deleting that obsolete
constructor and its sole historical refutation consumer, while preserving the
stronger universally quantified refutation verbatim. **The three module changes
are applied in this isolated review worktree for validation. They are not
authorized for canonical integration. The three-module compiler check passes.** The
fourth change, a whole-root guard in integrator-owned `PhysProof.lean`, remains
unapplied in the candidate patch.

## Exact decision requested

Approve the attached four-file patch as a bounded extension of
`prop-2026-08-02-004`: delete `spectralPVM_exists_axiom`, its private wrapper
`spectralPVM_exists`, public `spectralPVM`, private `constructSpectralPVM`, and
public `constructSpectralPVM_domain_scalarMeasure_axiom_yields_false`;
retain the unchanged stronger theorem
`domain_secondMoment_characterisation_yields_false`; update the audit controls
and add whole-root `assert_axiom_retired` protection. Compilation and review
are being prepared before this integration decision. This is removal of superseded declarations,
not proof of the old all-sets assertion and not a Borel restatement under old names.

The public deletions are explicit. Preserving their existing names with arbitrary
Dirac PVM witnesses would preserve superficial types while changing their
mathematical meaning, and is not proposed.

## Authorization evidence

`authorization.json` contains exact repository entries, including resolutions.

- `prop-2026-08-02-004` was approved: “DELETE with tombstone comments preserving
  the ZFC-independence finding; fresh consumer grep before deletion per bank §8
  step 3”. Its rationale named four private declarations. Two were already
  removed; the remaining axiom still has a public consumer outside that account.
- `prop-2026-09-05-001` already removed the unrelated false domain axiom, its
  wrapper and unconditional inconsistency corollary. Its stated plan preserved
  the conditional refutation artifacts. It does not establish permission to
  delete the surviving public artifact now.
- `prop-2026-09-20-001` requested Borel restatement of the surviving constructors.
  It expired on 2026-10-20; its resolution explicitly equates silence with
  rejection. This package does not reinterpret that proposal as approved.

## Fresh consumer graph

`consumers.json` records exact identifier occurrences across every source file
under `PhysProof/`, after removing nested comments and strings. At the base:

```
spectralPVM_exists_axiom
  -> private spectralPVM_exists
  -> public spectralPVM
  -> private constructSpectralPVM
  -> public constructSpectralPVM_domain_scalarMeasure_axiom_yields_false
```

The remaining non-declaration references are guards and a `#print axioms`
command. No other mathematical consumer was found by this source scan.
Compiler checking, not a lexical scan alone, must establish completeness after
the patch is applied.

The surviving refutation takes its disputed domain assertion as a hypothesis.
The already-proved `domain_secondMoment_characterisation_yields_false` instead
quantifies over **every** all-sets PVM assignment. Its complete theorem statement
and proof bytes are unchanged in the candidate, with SHA-256 recorded in
`validation.json`. No mathematical assertion is weakened to obtain a lower count.

## Existing replacement and mathematical limit

`RMKSpectralConstruction.lean` already proves `stepApprox_tendsto` (line 3371 at
the base) and `boundedBorelPVM_tie` (line 3397): existence of a Borel PVM with
strong dyadic convergence to the bounded self-adjoint operator. Its pure-kernel
guards already occur in `SpectralGeneralCaseAudit.lean`.

The old axiom asserts an all-sets PVM. The source records the
Banach–Kuratowski/Ulam obstruction at continuous-spectrum instances: under CH the
required total sigma-additive singleton-vanishing extension of Lebesgue measure
cannot exist. That metatheoretic argument is documented, not formally proved in
this task. The candidate tombstone preserves the distinction and its references.

## Verification and remaining implementation work

The initial report-only revision is `edcce67fae757ef78886f42f86a5d5f7b292d0ca`.
It preserves the original unapplied patch and its validation receipt. Following
coordinator review, a successor task claimed the three module paths and this
evidence directory, polished their narrative, and applied the proposed source
changes only in the isolated review worktree. The shared registry reserves
`PhysProof.lean` for the integrator, so that file remains unchanged locally.

`proposal-validation.json` records the current applied source hashes, the
preserved universal-refutation hash, and compiler status. `validation.json`
remains the historical report-only receipt. Source consumer inventory, exact
proposal status, and byte preservation have been checked. No old all-sets
theorem is claimed proved. The targeted wrapper build passes with 2927 jobs; its relevant output is
committed in `proposal-build-summary.txt`, while the complete local log is
bound by hash in the receipt. The universal refutation and the Borel
successors print only `propext`, `Classical.choice`, and `Quot.sound`. A fresh
903-file source scan finds no remaining code references to the removed
names. No full/root build was run under the coordinator resource limit. The integrator
must apply and check the whole-root retired-axiom guard, then regenerate the
canonical axiom census and other derived stores after an explicit public API
deletion decision. The candidate may need adjustment against newer main.

In plain language: the replacement bridge is already built, but an old signpost
still points through a condemned support. This proposal removes the old signpost
and its museum demonstration while retaining the stronger explanation of why
the support was unsuitable. Analogy confidence: 85/100; the actual obstacle is a
distinction between all subsets and measurable subsets, not physical decay.
