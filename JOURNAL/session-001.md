# Session 001 — 2026-03-12

## Goal
Bootstrap the full PhysProof project skeleton (Phase 0) and prove initial sorry's.

## What I tried

### Phase 0: Skeleton creation
1. Installed elan + Lean 4.29.0-rc6 toolchain with Mathlib dependency
2. Created Forgejo repo at `git@forgejo:mischa/PhysProof.git`
3. Installed continuous-learning tooling (scripts/, Makefile, JOURNAL/)
4. Launched 3 parallel agents to create 35 skeleton .lean files:
   - Agent 1 (Opus): 7 unbounded operator files — compiled clean on first pass
   - Agent 2 (Sonnet): 8 geometry/algebra files — 2 had build errors
   - Agent 3 (Sonnet): 20 physics files — 5 had build errors
5. Fixed all build errors across 2 rounds of parallel fix agents (12 files total)
6. Common issues: `SmoothManifoldWithCorners` renamed to `IsManifold`, `TopologicalGroup` → `IsTopologicalGroup`, `ᵀ`/`ᴴ` notation not available in subtype contexts, `λ` reserved keyword

### Proofs attempted
1. **`IsClosed.isClosable`** (Basic.lean) — proved via closure_eq + linearity of T
2. **`ext`** (Basic.lean) — attempted, domain set equality works but dependent type equality (Submodule + LinearMap) is fiddly. Left as sorry.
3. **`minkowskiMetric_symm`** (Convention.lean) — proved via `diagonal_apply` + `split`
4. **`minkowskiMetric_sq_eq_one`** (Convention.lean) — proved via `fin_cases` enumeration
5. **`IsSelfAdjoint.isSymmetric`** (Adjoint.lean) — blocked by `adjoint.toFun` being sorry'd

## What worked / what didn't
- **Worked**: Parallel agent creation of skeleton files — 3 agents created 35 files in ~15 minutes
- **Worked**: `fin_cases` for finite matrix computations (Convention.lean)
- **Worked**: `closure_eq` for closed-set arguments (Basic.lean)
- **Didn't work**: Trying to prove theorems that depend on sorry'd definitions (adjoint)
- **Didn't work**: `split` tactic on `Matrix.of` — need `diagonal_apply` to unfold first

## Formalization insights
- Mathlib v4.29.0-rc6 has renamed `SmoothManifoldWithCorners` → `IsManifold`, `TopologicalGroup` → `IsTopologicalGroup`
- `Matrix.diagonal` unfolds to `Matrix.of` which `split` can't handle — use `diagonal_apply` lemma first
- For `Group` instances, `mul_left_inv` is now `inv_mul_cancel`
- The transpose notation `ᵀ` and conjugate transpose `ᴴ` don't work inside subtype definitions — use `Matrix.transpose`/`Matrix.conjTranspose` with explicit `.val`
- Proofs on the critical path (adjoint → self-adjoint → spectral) are blocked in sequence — need to prove `adjoint.toFun` first to unblock downstream

## Files modified
- PhysProof.lean (root imports — all 35 modules)
- 35 new .lean files across Analysis/, Foundations/, Geometry/, Algebra/, Physics/, Targets/
- scripts/sorry-scan.sh (fixed bash array expansion bug + macOS grep -P incompatibility)
- .gitignore (added tooling entries)

## Sorry status changes
- `IsClosed.isClosable`: open → done
- `minkowskiMetric_symm`: open → done
- `minkowskiMetric_sq_eq_one`: open → done
- Total: 322 open, 3 done

## In plain language
This session was like framing out an entire house in one day: three work crews raised the walls of 35 empty rooms (the skeleton Lean files), each room holding a sticky-note placeholder (a `sorry`) where the finished proof will eventually go. Only three small rooms actually got furnished and signed off this day — two facts about how a spacetime measuring-ruler behaves (it reads the same read backwards as forwards, and applying it twice undoes itself) and one about closed sets. Crucially, some rooms cannot be finished until the one beneath them is built first: the plumbing for the 'adjoint' has to be laid before the 'self-adjoint' and 'spectral' rooms stacked above it can be completed, which is why most of the house was left framed but empty.
Analogy confidence: 80/100

## What should happen next
1. **Prove `adjoint.toFun`** — define T*y via Riesz representation. This unblocks `IsSelfAdjoint.isSymmetric`, `IsSelfAdjoint.isClosed`, and all downstream spectral theory.
2. **Prove `adjoint.domain_dense`** — show D(T*) is dense (needs closability assumption or weaker statement).
3. **Prove `ext`** in Basic.lean — needs careful dependent type handling (Submodule equality → LinearMap heq).
4. **Attack `spectrum_real`** — the key estimate ‖(T-z)x‖ ≥ |Im(z)|‖x‖ for self-adjoint T.
5. **Prove `leviCivita4`** — define via `Equiv.Perm.sign` from Mathlib.
