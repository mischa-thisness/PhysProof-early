# A pure marginal decouples, and crossed cuts preserve tensor factors

Author: Codex pure marginal worker. Investigation:
`codex-pure-marginal-2026-11-03`. No session was assigned or borrowed.

The owned leaf is `PhysProof/Physics/Quantum/PureMarginal.lean`, final SHA256
`0dcad902bf060bad7e1d62b1891d98a0a87e1731d240bbc9cf9deda2ebb0e0dd`.
The fresh fetched `origin/main` base is
`cd9ba72ae7e24743eb0ee4caa64428aefc4cc4e5`. This leaf needs no unpublished
worker predecessor. The parent acquired the exact source/META claim and
prepared the private worktree/cache before authoring began.

The four exports in `PhysProof.PureMarginal` prove:

- A pure right marginal of a pure bipartite ket forces its density matrix
  to be the product of its actual left marginal and that pure right state.
- The corresponding identity when the left marginal is pure.
- After regrouping `(a × b) × (c × d)` into `(a × c) × (b × d)`, the actual
  right partial trace of a product density matrix is the product of the two
  input right partial traces.
- The analogous crossed left partial trace identity.

The first pair derives product structure from the library's proved
pure-marginal/separability and separability/product equivalences. It does not
assume independence. Working with density matrices avoids making an
unjustified choice of ket phase. The second pair is an entrywise finite-sum
identity for arbitrary mixed input factors. The inverse of
`Equiv.prodProdProdComm a b c d` is the required relabeling direction.

The controls instantiate both factorization premises on actual normalized
product kets; show that two Bell pairs have independent uniform qubits on a
crossed cut; use dimensions `2 × 3` and `4 × 2` with different basis labels
to distinguish both retained marginals; and reject the assertion that the
qubit Bell marginal is pure. No entropy additivity helper is duplicated:
`SpectrumBroadcastInformationLoss.entropy_product` already exists. This
leaf does not prove the geometric four-region grid equivalence, an extensive
Bell-layer cut entropy formula, or any general gapped area law.

## Validation and attempts

Both exact sources, complete wrapper logs and actual exit sidecars are
retained. `attempts.json` binds each input source to its log and outcome.
Both full logs are losslessly gzip-compressed after independent review; the
receipt records original and stored hashes and byte-identical roundtrip checks.
A separate final-target excerpt remains plain for convenient inspection.

Attempt 1 exited 1. The first factorization theorem passed its transitive
guard, but the swapped ket's normalization caused a `simp` recursion, the
crossed identities still needed a final exchange of finite sums, and a
negative-control tactic ran after its goal had closed. The resulting
elaboration-error placeholders caused three guard failures. This was a
failed whole-leaf attempt, not a validated package; no source `sorry` or
axiom was added.

Attempt 2 replaced the normalization simplification with `Equiv.sum_comp`,
closed both crossed identities with `Finset.sum_comm`, and removed the
redundant control tactic. All theorem statements were preserved. The exact
wrapper command in `validation.json` used `PHYSPROOF_COORDINATION_ROLE=worker`,
the explicit agent/investigation identity, `LAKE_NO_EMIT=1`, and an unset
`PHYSPROOF_SESSION_ID`.

Final result: exit **0**, **18,282 jobs**, own leaf **7.8 seconds**, **zero own
warnings/errors**. All four named exports passed `assert_pure_kernel`; all
four explicit axiom reports contain only `propext`, `Classical.choice`, and
`Quot.sound`. The complete final log's original SHA256 is
`adfc32ab3716db817581ac4fdf1aefb723b30b8627e24ffefc868ba9edf44bb4`.
Dependency diagnostics include historical cache paths and existing warnings
and admissions; these are distinct from the checked named theorem closures.

The twelve routed manuals were checked byte-identical to the previously read
core/proof/parallel/coordination manuals at
`28f1b8a6dd4d8b0b1b074a8269609b6b80112d4a`. Broad declaration searches preceded
the edit; no duplicate of the four density bridges was found.

## Review and handoff boundary

Final hash-bound review receipts are in `reviews.json`. The parent reviewed
the complete final source and directly observed the final plain wrapper log,
with no actionable findings. Peer final reviews are retained separately.

The evidence is an author targeted local build and independent source
review with observation of the author's build. This is not an independent
clean replay, strict external-kernel verification, canonical integration,
full umbrella build, or publication. No root import, dependency source,
canonical checkout, lifecycle state, or mailbox was edited. The parent owns
registry submission and the Gemini handoff; the integrator owns integration
and release checks.

Signed source commit: `a26a5002c4ef15c5770e73e674adbfec0f27ad6b`. Normal hooks passed; their
complete output is retained in `source-commit.log`. The additive evidence commit
will be the submitted worker tip.

The normal source hook reported advisory catalogue drift from the new module.
It passed and left `.sorry-db` untouched; canonical regeneration belongs to
the integrator. No hook or signing bypass was used.
