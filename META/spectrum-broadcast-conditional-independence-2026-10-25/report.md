# Original-state conditional independence and SBS

The leaf defines the full quantum conditional total correlation of the actual four-party input state:

Cq(ρ) = S(SF1) + S(SF2) + S(SF3) − 2 S(S) − S(SF1F2F3).

All states and reductions are actual finite density matrices. Two applications of proved strong subadditivity, with an explicit permutation putting the pointer in the middle, establish Cq ≥ 0 without measurement, saturation, full-rank, or classicality assumptions. On an actual cq state, the exact cq entropy formula reduces Cq to the previously earned weighted full conditional correlation of its environment blocks. Zero prior weights remain allowed.

The general identity is

Cq(ρ) = Cq(Δρ) + gap(ρ) − gap(ρ_SF1) − gap(ρ_SF2) − gap(ρ_SF3) + 2 marginalCost(ρ).

The fragment maps commute with the actual pointer channel, and their pointer marginals agree with the input pointer marginal. Consequently, if the three actual local states are fixed by the same pointer measurement, the pointer marginal is stationary as a theorem and all local costs vanish. This yields Cq(ρ) = C(records after measurement) + gap(ρ). Neither contribution is assumed zero; each is separately known nonnegative.

Under this local fixedness and exact mutual-information saturation of the original local states, the leaf proves that the original state is fixed-pointer SBS if and only if Cq(ρ)=0. It also constructs the actual product-of-marginals SBS reference and bounds its trace distance from the original state by sqrt(2 Cq(ρ)). The factor sqrt 2 comes from combining the two previously earned error terms by Cauchy; the bound is explicitly nonsharp. Entropies use natural logs and trace distance is half trace norm. This is not a sharp quantum Pinsker claim.

## Controls

The rational GHZ-type state has actual local fixedness and local information saturation, Cq(ρ)=H(pointer)>0, and Cq(Δρ)=0. Thus conditional independence of the measured records can miss premeasurement coherence; the original-state quantity detects it.

The classical parity construction has zero dephasing gap and Cq=(log 2)/2>0. It is locally fixed and saturated but fails SBS; its resulting sqrt(2 Cq) error bound is strictly below one. It separately detects higher-order record correlation. The existing pairwise-product checks remain in the unchanged predecessor.

Three active mixed orthogonal records have Cq=0, exact local saturation/fixedness and actual SBS. The record matrices are proved non-idempotent, so the witness is not a disguised pure-record example. A zero-prior record may remain entangled with overlapping local supports while its actual block vanishes and Cq remains zero.

A separate full product of the existing coherent pointer ket and three fixed environment basis records has Cq=0 and all original local mutual informations equal its zero pointer entropy. Its dephasing gap is nevertheless binEntropy(9/25)>0, and it fails local fixedness and fixed-pointer SBS. This boundary shows why conditional independence and local saturation alone do not select the fixed pointer basis. The nonzero-entropy GHZ and mixed controls separately show the positive premises are jointly satisfiable.

## Original specification boundary

The original StrongQuantumDarwinism structure has only two per-fragment information lower bounds; its low_discord field repeats a lower bound. It supplies neither the full original-state Cq nor a global-information ceiling or actual local measurement invariance. QDarwinismSetup carries entropy oracles without a joint density matrix or consistency with actual reductions. The old SBS structure carries record data without equality to a joint density matrix. StrongQDImpliesApproxSBS remains an opaque zero-argument proposition. No existing definition, statement or axiom is changed or claimed retired.

The separate older GHZ oracle instance already demonstrates why a local information plateau does not impose a global classical ceiling. The new construction earns that distinction on actual states. This leaf does not identify LocalPointerFixed with optimized discord, does not optimize over bases or POVMs, and does not derive approximate readability from approximate local saturation. A full original specification replacement requires an explicit reviewed carrier and hypothesis decision. The exact fixed-basis criterion proved here is a mathematical construction toward that decision, not a silent migration.

## Evidence

The exact dependency is the independently reviewed signed InformationLoss commit e7df0991bbbdb74ea8f28ee3d1a361dd44ff5e18. The direct ordinary worktree was explicitly authorized after path/ref/ownership checks because of the confirmed slow/failing app context; there were zero managed creation requests for this task. The predecessor remains unchanged. All existing Lean/config files were hashed before source writes and matched the private cache donor before reflink copy. The copied artifact has a distinct inode and the same content hash.

Every compiler invocation uses taskset affinity18,19 before the unchanged wrapper, with LAKE_NO_EMIT=1. LEAN_NUM_THREADS=2 is also set but is not presented as a thread cap. Retained failed attempts are part of the evidence. Complete raw logs, snapshots and original attempt JSONs are retained in owned META, with deterministic gzip and verified roundtrips. Every new named declaration has a strict standard-only closure guard. Imported admission warnings and inherited native CPTP compiler PANIC replays are distinguished from this leaf's outcomes.

Validation is a targeted incremental private-cache build, not an independent clean or multi-kernel replay, full integration build, deployment or public readback. Root owns integration and publication. All nine scoped honesty scans returned zero findings. The conjunct scanner marks the arity of the two three-fragment predicates unaudited, a coverage statistic rather than a reported finding; the three actual marginal clauses and concrete simultaneous controls supply the semantic review. Source-only scans remain heuristic. The independent review receipt will be appended without rewriting the final source-bound validation.
