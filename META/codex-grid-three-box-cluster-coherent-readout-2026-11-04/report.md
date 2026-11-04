# One-site measurement contrast for the actual coherent cluster pair

The computational-basis measurement at F=(1,2) distinguishes the normalized
coherent plus/minus combinations of the actual cluster and partner vectors
perfectly. The same measurement gives both outcomes probability one half on
each original cluster/partner vector. The equal-prior binary success
probabilities are therefore one and one half, respectively.

The local effect is the diagonal indicator of the bit at F being zero. Its
positivity and that of its complement are proved, earning a normalized binary
POVM. The effects equal (I+Z)/2 and (I-Z)/2 for the actual public singleton
phase gate. The genuine local trace identity transfers the previously proved
phase expectations into actual Born probabilities. No probability or success
conclusion appears as a premise.

This is a concrete comparison of two choices of orthogonal pair under one
fixed measurement. It does not assert general quantum error correction,
coherent recovery, an all-region classification, or uncorrectability of a
known reversible phase operation. No measured-information extension is added.

## API and controls

The three public exports are:

- `threeBoxClusterCoherentReadout`: the actual singleton binary POVM.
- `threeBoxClusterCoherentReadout_perfect`: all four deterministic coherent
  plus/minus Born laws and binary success one.
- `threeBoxClusterCoherentReadout_original_half`: all four original-pair
  half-probability laws and binary success one half.

Each has an exact-name check, transitive pure-kernel guard, and explicit axiom
report. Three inline controls establish unequal actual coherent singleton
marginals (with region cardinality one), idempotence of both complementary
measurement effects, and the success difference of one half while keeping
the measurement fixed. The effects in this singleton construction are actual
projections; this statement does not concern the different sparse effects in
the earlier arbitrary-region readout.

## Scope and dependencies

The base is freshly fetched origin/main
`008fad11872b7399cf7f4014f07007232fdf9666`. It contains the reviewed CoherentPair
and GridLocalExpectations dependencies. Only those two leaves are imported;
measurement APIs are already supplied transitively. No dependency merge or
new generic bridge is needed. The prior fixed-region Born-pair calculation
supplied the trace-algebra proof pattern; all equations here use this actual
singleton phase gate and effect.

The twelve routed manuals were hash-revalidated against full readings earlier
in this continuous worker session, not claimed as fresh full rereads. Nine
source/dependency/toolchain pins are recorded. Parent acquired the exact claim
and prepared the private nonsymlink reflink cache under the completed seed's
shared lock. Safe setup metadata and an independent distinct-inode readback
are retained. This is a private seeded incremental build, not a clean replay.

Only the new leaf and this META directory are owned. The original area-law
source, predecessors, root imports, catalogues and canonical checkout are
unchanged. Parent handles worker mailbox and registry submission; Gemini owns
canonical integration and publication.

## Attempt-specific validation

All three attempts used:

`bash scripts/lake-build.sh PhysProof.Targets.GridThreeBoxClusterCoherentReadout`

The explicit identity was codex, this investigation, worker role, and
LAKE_NO_EMIT=1; PHYSPROOF_SESSION_ID was unset. The ordinary 500,000-heartbeat
budget remained in force. No new axiom, source admission, native_decide, or
budget override was introduced.

Attempt 1 FAILED (exit 1). The public POVM type omitted an explicit grid
size, leaving the vertex numeral type unresolved. Unknown identifiers and
kernel-guard failures propagated from that error; its source is unvalidated.
Attempt 2 FAILED (exit 1). After fixing the intended L=3 type, the private
effect equations needed explicit HermitianMat-to-Matrix coercion rewrites,
and one redundant tactic ran after its goal was closed. Both failed raw logs,
including propagated sorryAx diagnostics, are retained as failures.

Attempt 3 PASSED (exit 0): 18,416 jobs, actual own leaf compilation 2.5 seconds,
three checks/guards/complete explicit reports and all three controls. The
reports contain only propext, Classical.choice and Quot.sound. There were
zero own warnings or errors. Historical dependency diagnostics remain in the
full raw log and are distinct from this leaf's diagnostics.

Final source SHA-256:
`e2719f0d50916cb4fb302a3dc51603c51a14d4f3e8b290f2ccdbae5fbefb2457`.
Final raw log SHA-256:
`0924ac0fa5a83ff208052e9dfdd67e19bff7d31e8325f665b8d1e95a1517f0ce`.

The two theorem headers and all three complete controls are byte-identical to
the initial draft. The definition header gained its explicit Vertex 3 type;
its original unresolved header was not compiler validated and is not claimed
to be byte-identical. Its body is unchanged. Private effect coercion/arithmetic
normalization and removal of the redundant original-half proof tactic are
the remaining changes. Exact snapshots and the full delta are preserved.

All raw logs, wrapper streams, actual exit sidecars, identity/source receipts,
and source snapshots are retained losslessly. Gzip records include original
and stored hashes, sizes, roundtrip equality and trailing-whitespace counts.
The plain final-target excerpt is a reading aid, not the full log. The full
owned-file manifest excludes only itself and includes the signed source
commit receipt once created.

Evidence grade is author targeted incremental compilation plus independent
source/delta and observed-author-build reviews. It is not independent clean
replay, external-kernel verification, canonical integration or publication.

The normal signed source commit is `15f962b2a33315777dfaa3759911d0a8bdd68c49` (signature G). Normal hooks
passed. The catalogue guard emitted its advisory for a new Lean leaf; the
working catalogue was not regenerated or modified. Hook output is retained
separately from Lean diagnostics.
