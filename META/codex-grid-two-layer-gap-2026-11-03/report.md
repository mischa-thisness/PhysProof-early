# The actual two-layer output has no positive-gapped nearest-neighbor parent

Author: Codex two layer gap worker. Investigation:
`codex-grid-two-layer-gap-2026-11-03`; no session was assigned or borrowed.
The exact reviewed, signed, pushed and submitted dependency is
`f60ad84d219e3eafa13d22bf8e91a1a6611712aa`, the two-layer sharpness package.
The parent registered that dependency and claimed only the new leaf and this
META directory. Its stable private cache was reflinked under the seed's shared
build lock, then checked for separate inode/no symlink and setup-worktree.

Final source: `PhysProof/Targets/GridTwoLayerGapObstruction.lean`, SHA256
`699ad949341abaa2c3fd9b2ab5a77a25a003b30495db1dc6a218e52ff26cfab4`.

## Actual state and mathematical result

`twoLayerOutput` is the actual executor output of the previously proved two
layers on the all-zero basis vector. Its equality with the specified L4 maximal
cut state is inherited from the exact preparation theorem. The new proof
recovers its actual amplitudes: 1/16 on configurations with columns0=2 and
columns1=3, and zero otherwise. It does not name or modify private predecessor
helpers. In particular, a nonzero amplitude forces the bits at (0,0) and
(0,2) to agree.

`twoLayerPhasePartner` changes the amplitude sign according to the bit at
(0,0). Its pointwise absolute values equal those of the output, so it is
normalized. The finite configuration bijection flipping both paired bits
preserves the output and negates the partner. Reindexing the inner-product
sum therefore proves exact orthogonality. No global configuration enumeration
or assumed marginal identity is used.

For every actual onsite/nearest-neighbor Hamiltonian, the two vectors have
equal complex energy expectations. This is proved termwise in the actual
matrix/inner-product sum. Terms with vanishing amplitudes vanish. Equal phase
signs cancel. Differing signs on two supported configurations force changes
at both distance-two sites; the existing locality theorem forces those
Hamiltonian entries to zero. Neither an eigenvector nor a gap assumption
is used for this energy equality. Term-norm bounds and total Hermiticity are
bundled in IsGridHamiltonian but are not needed by the matrix-zero argument.

The exact eigenvector equation at real energy E0 and the FullSystemGap
inequality then force Delta<=0, by applying the gap inequality to the
normalized orthogonal partner. This core result needs no uniqueness or
separate ground-energy lower-bound assumption. A corollary excludes a positive
full-system gap for any grid-local UniqueGround model of this exact vector.
The proof concerns one finite exact state: no approximate-state, quantitative
stability, general gapped area-law or asymptotic result is asserted. It does
not claim all local marginals have been formalized as uniform.

## Controls and scope

The local zero Hamiltonian at Delta=0 inhabits the core eigenvector/gap
premises. A control explicitly proves the actual output and partner are
normalized, orthogonal and distinct. A second control uses the global
projector parent of this same output: it is Hermitian, has the output as
UniqueGround at zero and a gap lower bound of one, with the phase partner an
actual eigenvalue-one excitation. This parent has no asserted local
decomposition; the control shows why locality is essential and that the
orthogonal excitation is not vacuous.

## Exact attempts and evidence boundaries

Attempt 1 exited 1 after a reported 2.8s for the leaf. Dot notation selected
Equiv.Perm.sum_comp, a finite-subset theorem, instead of Equiv.sum_comp for
the full finite sum. This was the sole root elaboration error; three guards
inherited its placeholder. One overlong documentation line also warned.
The complete failed source and log are retained, not counted as validation.

Attempt 2 explicitly selects Equiv.sum_comp and wraps the doc line, with no
mathematical statement change. It passed with actual exit **0**, **18,352
jobs**, own leaf **3.1 seconds**, **zero own diagnostics**, all **nine named
transitive kernel guards** (two definitions and seven theorems), and three
explicit axiom closures containing only propext, Classical.choice and
Quot.sound. Neither attempt changes heartbeat budgets or disables guards or
linters. The final original log SHA256 is
`a6afae0c3961ef0fd8f97390481d0aea2b02fa1dae83c29de080b10806e9f213`.

Both exact snapshots, full logs and actual exit sidecars are hash-bound in
`attempts.json`. Full logs were losslessly compressed after all three final
reviews, with original/stored hashes and byte-identical roundtrip checks. A
plain final target excerpt remains. The parent and both independent peers
passed the full source and observed the exact final author log; receipts are
in `reviews.json`. `validation.json` records the command, identity, toolchain,
package revisions, source, results and subsequent signed source commit.

The evidence grade is an author targeted local incremental build plus
independent source reviews with observation of that build. Historical cached
dependency paths and inherited diagnostics remain in the complete logs;
these are distinct from the new named transitive closures. No independent
clean replay, external-kernel verification, full integration build, canonical
integration or publication is claimed.

The twelve routed manuals were verified byte-identical to manuals already
read during this continuous worker session. Relevant dependency source bytes
remain identical to the assigned predecessor; see `imports-and-reading.json`.
Only the owned new leaf and META were authored. Existing source, root imports,
canonical checkout, catalogue, lifecycle, registry and mailbox remain under
parent/integrator ownership. Parent fixed-tip verification and submission
follow the signed worker handoff.

Signed source commit: `ae3c759ea898a4d7e94481a31157b677fd5af89c`. Normal hooks passed, actual
return code zero and signature status G. Full output is retained in
`source-commit.log`; the ordinary catalogue-drift advisory left `.sorry-db`
untouched. No hook or signing bypass was used. The additive evidence commit
will be the submitted worker tip.
