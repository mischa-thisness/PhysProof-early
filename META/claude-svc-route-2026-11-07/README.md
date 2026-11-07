# claude-svc-route-2026-11-07: self_verification_chain route certificates

Worker: Claude Code (Opus 5.5), worktree
`/home/mischa/projects/PhysProof/.worktrees/claude-svc-route-2026-11-07`, branch
`claude/claude-svc-route-2026-11-07`, base `ef1273f8925a327a336a40fbf26621847334c5a2`.
Spec: `/home/mischa/projects/PhysProof-scratch/claude-loop-2026-11-07/specs/claude-svc-route-2026-11-07.md`
(revised Unit 1', Unit 2, revised Unit 3 "PinnedComputation").

No sorry added or removed. No axiom added. No statement or proof body of any
existing declaration changed (Soundness.lean differs from base, with all
comments stripped, only by one `assert_pure_kernel` line and one `example`;
see `detectors.txt`). No count moves.

## What landed

### (a) Unit 1': Soundness.lean docstrings made true and checked

`PhysProof/Foundations/Metatheory/Soundness.lean`

* `self_verification_chain_conclusion_degenerate` (line 753), docstring:
  * "zero axioms (not even the standard three)" replaced by the measured
    `[propext, Classical.choice, Quot.sound]`, with both entry points named
    (`BFState.write`'s Int `==` via core `Int.instLinearOrderPackage`;
    `bfExecOne`'s loop test via `instLinearOrderPackageUInt8`). Both instances
    are absent in v4.30.0-rc1 (`Init/Data/Int/Package.lean` and
    `Init/Data/UInt/Package.lean` do not exist in that toolchain; checked in
    `~/.elan/toolchains/`), so the s803 claim predates them.
  * "two-sided tripwire" replaced by "one-way statement pin", with what it does
    and does not catch.
* line 764: `assert_pure_kernel self_verification_chain_conclusion_degenerate`
  (build-checked axiom claim; outside the auto-generated sorry-guard block).
* line 769: `example : type_of% @self_verification_chain := fun _ _ _ =>
  self_verification_chain_conclusion_degenerate` (the pin). Mutation-checked in
  `checks/check_axioms_soundness_compiler.lean`: an input-pinned variant and a
  dropped-Link-1 variant both fail with a type mismatch; the instrument is
  validated in `checks/check_axioms_pin_instrument_control.lean` (`#check_failure`
  on the live type reports "unexpected success", exit 1 as expected). The MetaM
  check there prints `type=false value=false`: the certificate alone does not
  mention `self_verification_chain`, which is why the pin is needed.
* Route correction (spec Unit 1'(c), done in the same branch because Unit 2 is
  now in tree): docstring and module-level prose only, citing landed names:
  header `diffRationale` (lines 13-21), module doc "Kernel-BF Bridge" (lines
  50-70), NARRATIVE (lines 150-157), `typeCheck_rm_simulable` docstring (lines
  441-448), `verified_typeCheck_bf_simulable` docstring (lines 506-529),
  `self_verification_chain` docstring (lines 606-642), and two back-references
  in the `venv_powerset_injects` / `no_injective_venv_byte_encoder` docstrings.
  The svc docstring no longer plans an in-place strengthening; it says the
  restatement choice is the owner's (DIRECTIVES s837) and takes no position.
* NOT edited (they sit inside proof bodies, which the task keeps
  byte-identical): the comments at `typeCheck_rm_simulable` body (old
  :447-455), `verified_typeCheck_bf_simulable` body (old :496-504), and the svc
  body NOTE (old :597-605). They still name the RM-to-BF route. The svc NOTE
  keeps the "reopened s647" / "DO NOT close" markers, so the
  `.refused-escapes.json` binding still passes (registry_violations = []).

### (b) Unit 2: `PhysProof/Foundations/ItFromBit/CompilerIOFree.lean` (new, 398 lines)

Imports only `PhysProof.Foundations.ItFromBit.Compiler` (no Metatheory import,
per the spec's layering note).

| line | declaration | plain statement |
|---|---|---|
| 101 | `NoIO`, 109 `NoIOL` | instruction / program with no `.input`, `.output` at any depth |
| 140, 143 | `not_noIO_output`, `not_noIO_input` | the predicate is not trivial |
| 149 | `step_noIO` | one step keeps I/O-freeness and the output buffer |
| 190 | `run_noIO` | a halting run of an I/O-free program leaves output unchanged |
| 209 | `noIOL_output_free` | any I/O-free program's run is `none` or `some []` |
| 256 | `noIOL_compile` | every `compile rm` is I/O-free |
| 277 | `compile_output_free` | every run of `compile rm` on every input is `none` or `some []` |
| 286 | `compile_never_emits_a_byte` | it is never `some [b]` |
| 303 | `no_compiled_machine_witnesses_byte_family` | for nonempty `α`, any `v : α → UInt8`: no `rm` makes `compile rm` the program of `∀ a, ∃ inp k, run = some [v a]` |
| 318-325 | `ioShim`, `haltRM`, `incHaltRM` | I/O glue (one `,`, one `.`) around `compile rm`; two tiny machines |
| 331 | `not_noIOL_ioShim` | the glue is outside the fragment |
| 340 | `ioShim_halt_echoes` | glued halting machine echoes every byte |
| 351 | `ioShim_witnesses_byte_family` (`-- degenerate-by-design`) | glued program witnesses the unpinned one-byte shape for every verdict |
| 358 | `ioShim_inc_example` | glued `inc R0; halt` maps 41 to 42 |

Plus `#check` lines and four `example`s (369-385), and `assert_pure_kernel` on
the eight headline results (389-396).

**Deviation from the task's name list.** The task listed
`rm_route_cannot_witness_svc_conclusion` in this file. It was replaced by the
checker-free generic `no_compiled_machine_witnesses_byte_family`, for two
reasons: (1) the svc-specific form mentions `verdictByte`/`typeCheck`, so it
needs `import ...Metatheory.Soundness`, and the spec asks that ItFromBit not
import Metatheory; (2) the name "rm route cannot witness" overclaims: the
review probe `probes/self_verification_chain/review_compiler_iofree/check_shim_escape.lean`
shows a 12-instruction I/O shim around `compile` does witness the live
conclusion, so only the bare compiler image is ruled out. The svc instance is
a one-line specialization, checked (not landed) in
`checks/check_axioms_soundness_compiler.lean` (the `example` with
`α := VEnv × VConstant × Nat`).

### (c) Revised Unit 3: `PhysProof/Foundations/ItFromBit/PinnedComputation.lean` (new, 358 lines)

Imports `PhysProof.Foundations.ItFromBit.GapCorrectness` and
`Mathlib.Tactic.DeriveCountable`. Checker-free; does not import Metatheory.

| line | declaration | plain statement |
|---|---|---|
| 98-153 | `BFMirror.BFTree`, `BFNode`, `toNode`/`toTree`, `ofNode`/`ofTree`, `ofNode_toNode`, `ofTree_toTree` | non-nested mirror of BF syntax with a left inverse (no axioms) |
| 163 | `instance : Countable (List BFInstruction)` | BF programs are countable |
| 172 | `bfRunOnInput_det` | two halting runs of one program on one input agree |
| 189 | `PinnedOn enc v` | one program, input `enc a`, output exactly `[v a]`, for all `a` |
| 204 | `pinned_family_not_all` | if ℕ injects into `α` and `out` takes two values, some `out ∘ w` is not pinned, for every encoder |
| 248 | `pinnedOn_not_universal` | byte-valued form |
| 262 | `gapDetector_pinned` | positive control: the gap verdict is pinned under `encodeUnary` (repackages `gapDetectorUnary_correct`) |
| 269 | `gap_verdict_nonconstant` | the gap verdict is not constant |
| 278 | `gap_domain_has_unpinned` | negative control on the same domain/encoder |
| 286 | `smuggle_injective` | prefixing the verdict keeps an encoder injective |
| 291 | `bfEcho_prints_head` | `,.` prints the first input byte |
| 302 | `pinned_with_smuggling_encoder` (`-- degenerate-by-design`) | gate (ii): a verdict-dependent injective encoder pins every verdict via the echo |

Plus `#check` lines, five `example`s (315-344) including the encoder mutant
control (334: under a constant encoder the gap verdict is NOT pinned), and
`assert_pure_kernel` on nine results (347-355).

Left out, per the revised unit: `FinVEnv`, `svcEncode`, `SVCPinned`,
`svcPinned_stub`, any `self_verification_chain_pinned`, a second `Pinned`
predicate, and the optional VEnv corollary `pinned_refutable_every_encoder'`
and `pinned_factors` (both would need a Metatheory import).

## Non-vacuity and mutant controls

* CompilerIOFree: `not_noIO_output`/`not_noIO_input` (predicate not trivial);
  concrete run `bfRunOnInput (compile incHaltRM) [7] 5000 = some []` (the
  halting branch occurs); family theorem instantiated at `α = Unit`; two-sided
  control `ioShim_witnesses_byte_family` + `not_noIOL_ioShim` (two I/O
  instructions of glue break the property); `ioShim_inc_example` (compiled
  machine does real work through the glue).
* PinnedComputation: positive `gapDetector_pinned` with non-constant verdict;
  negative `gap_domain_has_unpinned` on the same domain and encoder; mutant
  `example` (constant encoder cannot pin the gap verdict); the smuggling gate.
  The scratch check also confirms `#check_failure` of the echo against the
  constant encoder.
* Soundness pin: two mutants fail, instrument validated (see (a)).

## What this does NOT prove

* Nothing here proves, restates, or advances
  `PhysProof.Metatheory.self_verification_chain`; its sorry stays, its
  statement is unchanged, and the open count does not move.
* `compile_output_free` and friends rule out only the bare compiler image.
  With I/O glue and an answer-dependent input the unpinned shape is degenerate
  again (`ioShim_witnesses_byte_family`). Whether a pinned statement is
  provable through some extension of `compile` is open; it needs a BF
  simulation theorem with input and output for an unbounded input family,
  which is not in tree.
* `pinned_family_not_all` is a cardinality fact valid for any countable
  program class; its unpinned verdict is non-constructive and says nothing
  about BF's computational power.
* `PinnedComputation.lean` is not registered as the svc statement-repair spec;
  do not log it as an attempt that advances self_verification_chain.

## Relation to the open target

Target: `self_verification_chain` (Soundness.lean:643, body sorry). It stays
DEGENERATE as typed (`self_verification_chain_conclusion_degenerate`). This
branch (i) makes the two false docstring claims true and build-checked, (ii)
lands the kernel certificate that the docstring's old closure route through
`compile` cannot produce an output byte, and (iii) lands the checker-free
pinned shape with two-sided controls. None of these closes the target; the
real content (countable environment type, checker-independent encoder, real
checker `typeCheckFin`, BF-with-I/O Turing completeness) remains open and the
restatement is Mischa's decision.

## Integrator requests

1. Root imports for `PhysProof.lean` (not edited here):
   ```
   import PhysProof.Foundations.ItFromBit.CompilerIOFree
   import PhysProof.Foundations.ItFromBit.PinnedComputation
   ```
2. New-module review / glossary entries for `CompilerIOFree.lean`
   (dashboard id `bf_compiler_io_free`, blockedBy `bf_compiler`) and
   `PinnedComputation.lean` (id `bf_pinned_computation`, blockedBy
   `bf_gap_correctness`); both blockedBy ids exist as `@dashboard` ids
   (`Compiler.lean:2`, `GapCorrectness.lean:2`).
3. `.sorry-db` regeneration: `self_verification_chain` moved from line 574 to
   line 643 (docstring growth only).
4. Follow-ups outside this task's claimed paths:
   * `Compiler.lean` docstring at `compile` (lines 384-388): "This suffices for
     demonstrating Turing completeness" overclaims; the compiler is I/O-free
     and register-capped (cite `compile_never_emits_a_byte`).
   * Body comments in Soundness.lean that still name the RM-to-BF route
     (inside `typeCheck_rm_simulable`, `verified_typeCheck_bf_simulable`, and
     the svc body NOTE): left byte-identical by rule; if the owner allows
     comment edits inside bodies, the svc NOTE must keep a "reopened" or
     "DO NOT close" marker within 35 lines below the theorem line.
   * `.refused-escapes.json` note for self_verification_chain, the
     Papers/bootstrap copies (index.html, CHAPTER-PLAN.md,
     drafts/04-classifier.tex, drafts/06-extensions.tex, predrafting
     02-module-paths.md:67), Papers/modules/PhysProof_Foundations_Metatheory_Soundness.html:216,
     and the dashboard glossary still describe the RM-to-BF closure route or
     the pre-s647 conclusion. heartbeats.md stays unedited (historical).
   * The s1051 record listing `#print axioms self_verification_chain` as
     `[propext, sorryAx, IsDefEq]` is stale; measured now:
     `[propext, sorryAx, Classical.choice, Quot.sound, IsDefEq]`.
5. Decisions Mischa owes (unchanged by this branch): D1 restate as new
   declarations or retire the self-reference claim; D2 environment type and
   canonical encoder, separate `typeCheckFin`; D3 fund BF-with-I/O
   Turing-completeness; D4 register svc as statement-repair project #3.

## Evidence files

* `build-receipt.json`: base SHA, sha256 of each changed file, toolchain,
  build commands, exit codes, last lines, `#print axioms` per headline.
* `detectors.txt`: the five honesty detectors, commands and relevant output.
* `checks/`: the scratch axiom/mutation check files and their outputs, run
  with the worktree's `.lake` on `LEAN_PATH`.
