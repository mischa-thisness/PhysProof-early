# STOKE integration: verified worker branch, canonical landing pending

Mischa requested full integration of Schkufza, Sharma and Aiken's ASPLOS 2013
paper and an assessment of its interesting, surprising and novel contribution
to PhysProof. This branch supplies a source-audited research report, an actual
Lean consumer of the existing Brainfuck semantics, a reproducible search
experiment, adversarial review and a concrete canonical landing patch.

Author/coordinator: Codex STOKE integration worker. Investigation
`stoke-integration-2026-10-13`, no session assigned. Base:
`f965fdf8438e21d9178a0a6d2ea298c49b904fdf`, freshly fetched before writing.
All work happened in separately claimed worktrees; primary-checkout changes
and other active proof submissions were preserved.

## Exact handoff

Use the exact submitted HEAD of registry task `stoke-integration-2026-10-13`,
branch `codex/stoke-integration`. The following child submissions are merged
with their signed history retained:

| Task | Exact child SHA | Owned contribution |
|---|---|---|
| `stoke-proof-2026-10-13` | `d050a95ea17eaa8b7440eac1b59dc9013584a94f` | New Lean module and proof receipts |
| `stoke-research-2026-10-13` | `db75b1511162381f379bd68059de902b24459c89` | Research report, guide and source provenance |

The combined source revision tested by the final wrapper builds is
`6c27479a2321b4cbf4009dc2128aa17db70fee6d`. Later changes on this worker branch
add integration evidence and this handoff only. The registry pins the final
commit and evidence blob hashes without making a receipt self-referential.
Merge the combined submitted revision; an isolated final evidence commit does
not contain the source contribution by itself.

## Result and validation

The new acceptance algorithm preserves successful specified outputs and
nonincreasing cost over any finite sequence of proposed programs. Counterexample
refinement strictly grows a previously passing sample and removes the failed
candidate. A NOT-only language provides a kernel-checked example where every
correct local path is blocked but exploration through a wrong intermediate can
reach a shorter correct program. The existing 19-instruction Brainfuck detector
is accepted against the 102-instruction version with its encoding, domain and
fuel conditions intact. The `[2,1]` off-image control rejects domain broadening.
Existing public statements are unchanged.

Final combined-checkout evidence is in [validation.json](validation.json).
The full existing root build passed **9,036 jobs**; the new module's separate
targeted build passed **870 jobs** with **13 pure-kernel guards**. Both use the
required wrapper and `LAKE_NO_EMIT=1`. Printed closures contain only standard
Lean axioms. This is local compilation with a private copy-on-write cache,
not a clean public bootstrap or independent binary replay.

Eight Python regression tests passed. The independent reviewer replayed all
48 saved runs and separately evaluated all 6,561 programs on all 16 inputs per
target. The receipt records finite optima, singleton correct components,
37 sample-perfect false candidates rejected and 5,819 incorrect exploratory
moves. Every retained incumbent is correct in the declared finite model.
The deliberately trapped comparison is not a general performance benchmark;
the already-optimal control contributes no discovered improvement. Python
execution is not represented as Lean-verified.

The official errata's cost-difference correction is used. No new physics
derivation, x86 implementation, MCMC convergence theorem, runtime measurement,
program minimality result or experimental-validation count is claimed.

## Canonical landing for the designated integrator

`docs/COORDINATION.md` assigns root imports, canonical reports, `main` and
publication to the named integrator. They have not been modified by this worker.
The new module is compiled explicitly, but is not yet imported by the canonical
root. Therefore the existing-root full build plus targeted module build is not
a claim that the proposed canonical root-import change has been built.

1. Verify the registry's exact combined SHA and the child SHAs above; merge
   the reviewed combined branch under the existing integrator protocol.
2. Review and apply [canonical-landing.patch](canonical-landing.patch). It adds
   the one root import and a discovery link in `docs/PROJECT-CONTEXT.md`.
   `git apply --check` passed on this source. Recheck against the landing tip.
3. Run the full wrapper build with the root import present, regenerate the
   canonical source/signature/trust/reference reports using the established
   lifecycle, and run required integrity, honesty and smoke checks. Do not
   copy worker-generated canonical stores; none are supplied here.
4. Push verified `main`, record any publication/readback separately, and close
   all three registry submissions with `coordination.py integrate` after
   freshly fetching and verifying their exact SHAs are ancestors of main.

No user approval is being inferred from the existence of this handoff, and no
main integration or publication success is being claimed. No new session,
global lifecycle, deployment, autonomous search-loop change or external
communication was initiated.

## Reflection

The most useful finding was the existing detector's domain boundary, not a
promise that random search is powerful. Successful execution must be part of
the specification: two timed-out programs can agree without accomplishing the
task. The source corrections and rejected sample-perfect candidates make the
same point operationally: promising scores are evidence for where to look,
while an exact obligation decides what may be retained.

In plain language: a workshop can try defective keys while keeping a working
key in a separate drawer. A replacement enters that drawer only after opening
every declared lock at no greater chosen cost. Confidence: 92/100. The lock
list is finite and the cost need not be real time; the metaphor makes no claim
about unlisted locks, physical energy or search efficiency.
