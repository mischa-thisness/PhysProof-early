# Actual finite perfect quantum records

Author: Codex finite quantum perfect records worker. Assigned session 1015.
Task: `finite-quantum-perfect-records-2026-10-25`.
Exact reviewed base: `3e33e34b248c24b5f37af093f7f868bb66166075`.
Dependency: `finite-quantum-record-discrimination-2026-10-25`.

The new leaf proves that actual finite density matrices admit a perfect labeled
POVM exactly when their actual supports are pairwise orthogonal. It includes a
separate weighted criterion: average success is one exactly when the states with
nonzero prior weights have pairwise orthogonal supports. Inactive states are
unrestricted. This formalizes a standard operational characterization of
orthogonal quantum records, not a new physical discovery.

## Actual objects and proof

The states are the pinned `MState d`, their matrices are `ρ.m`, and measurements
are normalized positive `POVM ι d` objects. Success uses the actual Born outcome
`Λ.measure (ρ i) i`. Support is `HermitianMat.support`, the range of the actual
matrix linear operator, not a newly stipulated relation.

`support_le_ker_iff` connects the actual range/kernel relation to zero matrix
multiplication through the faithful `Matrix.toEuclideanCLM` equivalence.
`inner_zero_iff_mul_zero` uses the pinned proved PSD trace-pairing zero theorem.
Conjugate transpose earns symmetry of the zero product. These facts prove

```
exists binary POVM reading rho and sigma perfectly
    iff rho.m * sigma.m = 0
    iff rho.M.support <= orthogonal(sigma.M.support).
```

The earlier earned binary Helstrom endpoint also yields
`TrDistance ρ σ = 1` iff these actual supports are orthogonal. Its convention
remains one-half of the matrix trace norm. No generic admitted trace-norm
triangle inequality, optimization theorem, quantum relative-entropy identity,
or opaque strong-QD proposition enters this argument.

For any selected finite label set `a`, take each selected state's actual support
projection `P_i`, and zero for unselected labels. Functional calculus proves
that each `P_i` is a star projection, has the original kernel and range, and
fixes its own state. Pairwise zero state products force pairwise zero projection
products. Finite induction proves `S = sum_i P_i` is a star projection, so
`R = 1-S` is positive. For an explicit default label `i0`, the actual POVM is

```
E_i = P_i + (if i=i0 then R else 0).
```

Positivity and normalization are proved before readout. Every selected state
satisfies `S rho_i = rho_i`, hence `R rho_i = 0`; its correct Born outcome is
therefore one. The default may itself be inactive. Unused Hilbert-space
components are not silently omitted.

Conversely, a probability-one outcome in an actual normalized distribution
forces the other outcomes to have probability zero. Any selected POVM effect
is bounded by the identity because the other positive effects sum to its
complement. The binary criterion then gives the pairwise zero products.

The unweighted theorem takes `i0 : ι` explicitly. Without this nonempty-label
witness, an empty family would satisfy pairwise orthogonality vacuously while a
normalized empty-outcome POVM need not exist. In the weighted theorem, the
normalized prior itself earns nonemptiness. A sum of nonnegative deficits
`w_i * (1-p_i)` proves that average success one is equivalent to correct outcome
one on every nonzero-weight label. No premise assumes the desired POVM exists.

## Controls

- Three actual mixed states on `Fin 3 × Fin 2` each put probability `1/2` on
  their own two-dimensional block and zero elsewhere. Their products vanish
  between distinct labels. The actual three-label perfect POVM exists. Each
  density matrix fails `rho^2=rho`, so these are mixed records rather than only
  rank-one basis examples.
- An actual three-label qubit ensemble contains the mixed states
  `diag(3/4,1/4)` and `[[1/2,1/4],[1/4,1/2]]`. The previously earned nonzero
  commutator prevents their products from both vanishing, so no POVM perfectly
  reads all three labels.
- The prior `(1/2,1/2,0)` with records `(basisZero,basisOne,basisZero)` admits
  weighted success one. The inactive third state has a nonzero product with
  the active first state. No unweighted all-label perfect POVM exists. This
  explicitly distinguishes the two criteria and tests the zero-weight boundary.

## Original-interface boundary

`SpectrumBroadcast.lean` still contains exactly the original opaque proposition
`StrongQDImpliesApproxSBS` and axiom
`strong_qd_implies_approx_sbs : StrongQDImpliesApproxSBS`. Neither is edited or
claimed proved. The original SBS record uses basis-free `DensityOperator`
objects and `LinearMap.trace (rho.op.comp sigma.op) = 0`; its weights are strictly
positive. This leaf earns the corresponding actual finite matrix support/readout
mathematics, but does not silently identify the two representations or add a
missing joint-state reconstruction field. The new optional zero-weight model is
explicitly separate from that original strictly-positive convention.

The inherited complete 103-row inventory and its 45 original-source hashes are
available in the reviewed predecessor's META directory. The preservation receipt
in this task rechecks those hashes against the worker and exact base. That is a
source-preservation check, not a new mathematical audit of all 103 axioms.
Foreign-owned DensityOperator, QuantumInfoBridge, Redundancy and every existing
source remain unchanged. Permanent paper admissions remain unchanged. This
submission adds no axiom and retires no original axiom.

The result earns the operational distinguishability component needed for a
content-bearing finite SBS account. It does not establish quantum discord
characterizations, Holevo equality, general quantum Pinsker, arbitrary-basis
approximate SBS reconstruction, a nondisturbing instrument theorem, or migration
of the original opaque specification.

## Validation and ownership

`validation.json` binds the final source bytes and Git blob to the targeted
wrapper command, exact toolchain and dependency pins, source snapshot, raw log,
strict guards, complete printed closures, and all failed attempts. The final
counts and compiler output are in that receipt and `validation-output.txt`.
All builds use the assigned worker identity, session 1015, two threads and
`LAKE_NO_EMIT=1` in this isolated worktree. The compact honesty receipt reports
nine one-file heuristic scans; these are distinct from actual transitive
kernel-axiom checks. Eight scans report no findings. The unused-hypothesis
scanner reports one low-confidence advisory for `hij` in `blockRecord_orthogonal`;
its `split_ifs`/`simp_all` proof uses that hypothesis to exclude overlapping
nonzero block indicators. The raw advisory and adjudication are retained, rather
than relabeled as a zero-finding scan.

The private cache donor is the fixed reviewed Helstrom predecessor. The cache
receipt records 2,287 matching source/config files, exact donor identity, private
distinct inodes, and the hash/path of the full local match manifest. This is
incremental private cache reuse, not an independent clean replay, multi-kernel
verification, full-project build or publication.

Imported QuantumInfo output replays admitted-declaration warnings and five
native compiler PANIC diagnostics under `QuantumInfo.Finite.CPTPMap.CPTP`.
`imported-diagnostics.json` records their exact lines, inherited section, raw log
and hash. Those cached diagnostics are distinct from the new leaf's actual
proof closures and successful compilation; no clean native rebuild of imported
packages is claimed. Reading coverage remains unverified by the Claude-specific
transcript checker, despite the worker's routed-manual reads.

Exactly one managed worktree creation completed normally, operation
`bb3f8c34-c135-4034-9ce2-79104d58fa7d`. The atomic claim covers only this leaf and
its META directory. Live seats and registry were observed before claiming; the
canonical checkout, active release, foreign claims and all prior fixed worker
submissions were preserved. Root owns integration, full build, lifecycle and
publication. The worker submits only a fixed signed branch.

All seven attempts retain exact source snapshots and full raw logs. Attempts 01,
02, 04 and 06 failed; attempts 03, 05 and 07 passed. The failed runs exposed
linear-map/matrix coercions, doc-comment placement, finite-support simplification
and concrete distribution normalization. Attempt 07 passes 8311 jobs with the
new leaf taking 29 seconds, no new-leaf warnings, 34 strict guards and 15 complete
standard-only printed closures. These are local incremental build results.
