# claude-svc-route-2026-11-07: self_verification_chain route certificates

Worker: Claude Code (Opus 5.5), worktree
`/home/mischa/projects/PhysProof/.worktrees/claude-svc-route-2026-11-07`, branch
`claude/claude-svc-route-2026-11-07`, base `ef1273f8925a327a336a40fbf26621847334c5a2`.
Spec: `/home/mischa/projects/PhysProof-scratch/claude-loop-2026-11-07/specs/claude-svc-route-2026-11-07.md`
(revised Unit 1', Unit 2, revised Unit 3 "PinnedComputation").

Three commits: `a3e2a92e5` (first round), `a4f42847f` (fix round) and a
round-2 commit on top of them (see "Round 2" and "Fix round" below). Line
numbers in this README are for the round-2 head.

No sorry added or removed. No axiom added. No statement or proof body of any
existing declaration changed: Soundness.lean differs from base, with all
comments stripped, only by one `assert_pure_kernel` line and one `example`
(the statement pin); the full source text of `self_verification_chain`,
`verified_typeCheck_bf_simulable`, `typeCheck_rm_simulable` and
`self_verification_chain_conclusion_degenerate` from the declaration keyword
to the end of the body is byte-identical with base (see `detectors.txt`).
No count moves.

## Round 2 (2026-11-07 UTC, third commit)

The round-1 recheck of `a4f42847f` found one blocking defect, now fixed:

* **The typed-binder pin missed implicit and instance binders at the ends.**
  When the expected type starts with an implicit binder, or has an implicit
  or instance-implicit binder right before the conclusion, Lean's
  elaborator introduces that binder on its own (implicit lambda). So the
  `a4f42847f` pin still elaborated with `{h0 : False}` added before Link 1,
  or `[Fact False]` or `[Nonempty VEnv]` added after Link 3: a changed,
  and in the first two cases vacuous, statement. Fixed by the reviewer's
  preferred, verified form (Soundness.lean:826-838):
  `example : type_of% @self_verification_chain := no_implicit_lambda% fun
  (_ : <Link 1>) (_ : <Link 2>) (_ : <Link 3>) => no_implicit_lambda%
  self_verification_chain_conclusion_degenerate`, binder types unchanged.
* **Mechanism wording corrected.** Lean's `fun` elaborator discards the
  unification of each binder type with the expected domain
  (`propagateExpectedType` in the toolchain's `Lean/Elab/Binders.lean`
  does `discard <| isDefEq ...`). What rejects a mismatch is the type check
  of the body against what is left of the expected type, and the final
  type check of the whole lambda against the live type. The pin docstring
  (:757-794), the code comment (:812-825) and the svc docstring (:618-622)
  now say this.
* **Remaining boundary stated.** With this form, turning a link's explicit
  binder into an implicit one (for example `{h_sound : ...}` for
  `(h_sound : ...)`) is NOT caught: only binder information changes, and
  definitional equality ignores it. The definitionally equal restatement
  (Link 1 with the stub unfolded) is still not caught either. Both are
  boundary controls in the mutant suite and both elaborate.
* **Mutant suite extended** (`checks/gen_pin_checks.py`): mutants J
  (`{h0 : False}` before Link 1), K (`[Fact False]` after Link 3) and L
  (`[Nonempty VEnv]` after Link 3). All twelve mutants now fail with
  `Type mismatch`. The generator also shows that the `a4f42847f` form
  (the in-tree term with both wrappers removed) elaborates against J, K and
  L, and adds the binder-made-implicit boundary control. The live controls
  and the defeq boundary control still elaborate; the instrument control
  still reports `unexpected success` (exit 1).

Unchanged: `CompilerIOFree.lean` and `PinnedComputation.lean`; the statement
and body of `self_verification_chain` and of every pre-existing declaration
(byte-identical with base); the sorry. With comments stripped, Soundness.lean
differs from `a4f42847f` only by the two `no_implicit_lambda%` tokens.

Non-blocking items from the recheck: the `a3e2a92e5` title still overclaims
(no-amend rule; corrected title in integrator request 2); the orphan and
`.sorry-db` items stay integrator requests (`self_verification_chain` is now
at line 662, from docstring growth only); the out-of-scope follow-ups stay
listed below.

## Fix round (second commit)

Two adversarial reviews of `a3e2a92e5` found four blocking defects. All four
are addressed:

1. **The pin did not check hypothesis content.** The first-round pin
   `fun _ _ _ => self_verification_chain_conclusion_degenerate` takes its
   binder types from the expected type, so it checked only the number of
   hypotheses and the conclusion. The docstring's "any hypothesis" was false
   (the reviewers' probes elaborate with Link 2 replaced, and with all three
   links replaced by `False`). Fixed by the reviewers' preferred route: the
   pin's three binders now carry explicit types, spelled as the link
   hypotheses are spelled today (now Soundness.lean:826-838). The fix-round
   docstring, code comment and svc docstring said this checked each link
   hypothesis, their number and order, and the conclusion. That was false
   for an implicit or instance binder added first or last; round 2 fixed
   the pin and the wording (see "Round 2"). The defeq boundary was stated
   and checked: a definitionally equal restatement (Link 1 with the
   constant `typeCheck` stub unfolded to `TypeCheckResult.outOfFuel`) passes.
   New mutation checks: `checks/check_axioms_pin_mutants.lean` (see below).
2. **False module-doc sentence about `kernel_simulable_by_bf`.** Replaced
   (Soundness.lean:68-73): it is proved, but only by a program that depends
   on the decision bit alone and ignores the computation; the full kernel
   simulation has a proof strategy, not a proof.
   `checks/check_axioms_kernel_simulable.lean` prints its axioms
   (`[propext, Classical.choice, Quot.sound]`, no `sorryAx`) and confirms its
   type does not mention `typeCheck`.
3. **First commit's title overclaims.** "...so the bootstrap's named route
   cannot witness the self-verification chain" asserts the negative result
   that this README rejects as an overclaim (an I/O shim around `compile`
   does witness the live conclusion). The fix round was told to add a new
   commit and not to amend, so the title of `a3e2a92e5` cannot be changed
   here. Corrected title, for use if the integrator squashes or rewrites:
   **"The RM-to-BF compiler can never print a byte, so no bare compiled
   machine can be the self-verification chain's program"**. The fix-round
   commit message repeats this.
4. Same defect as 1, found by the second reviewer with a different mutant
   (all three links replaced by unrelated Props). Covered by mutant D.

Non-blocking notes also addressed: the stale body NOTE comments of
`self_verification_chain` and `verified_typeCheck_bf_simulable` are now
flagged in their docstrings (:533-538, :657-661) as predating and superseded
by the docstring (the bodies stay byte-identical, so the "reopened s647" /
"DO NOT close" markers stay at :685/:689, within 35 lines of the theorem at
:662); the muddled "glue is not enough on its own" sentence is reworded
(:524-529); `set_option maxRecDepth 100000` in CompilerIOFree.lean is now
scoped with `in` to the three closed computations that need it (:335,
:357, :377) instead of the whole file (the first rebuild showed
`ioShim_halt_echoes` needs it as well as the two `decide +kernel` sites); the
uninformative `#check_failure` in `checks/check_axioms_pinned.lean` is
removed (it failed on `rfl` elaboration over a bound variable, not on the
claim); README line ranges corrected; follow-up list extended.

## What landed

### (a) Unit 1': Soundness.lean docstrings made true and checked

`PhysProof/Foundations/Metatheory/Soundness.lean`

* `self_verification_chain_conclusion_degenerate` (line 799), docstring:
  * "zero axioms (not even the standard three)" replaced by the measured
    `[propext, Classical.choice, Quot.sound]`, with both entry points named
    (`BFState.write`'s Int `==` via core `Int.instLinearOrderPackage`;
    `bfExecOne`'s loop test via `instLinearOrderPackageUInt8`). Both instances
    are absent in v4.30.0-rc1 (`Init/Data/Int/Package.lean` and
    `Init/Data/UInt/Package.lean` do not exist in that toolchain; checked in
    `~/.elan/toolchains/`), so the s803 claim predates them.
  * "two-sided tripwire" replaced by "one-way statement pin" (:757-794),
    with what it checks (the content, number and order of the link
    hypotheses, and the conclusion, up to definitional equality), how (the
    type check of the body and of the whole lambda, not per binder), and
    what it does not catch (a definitionally equal restatement; a link's
    explicit binder made implicit; `typeCheck` becoming a real checker; a
    corrected statement added beside this one; deleting both certificate
    and pin).
* line 810: `assert_pure_kernel self_verification_chain_conclusion_degenerate`
  (build-checked axiom claim; outside the auto-generated sorry-guard block).
* lines 826-838: the pin, `example : type_of% @self_verification_chain :=
  no_implicit_lambda% fun (_ : <Link 1>) (_ : <Link 2>) (_ : <Link 3>) =>
  no_implicit_lambda% self_verification_chain_conclusion_degenerate`, binder
  types spelled out.
* Route correction (spec Unit 1'(c)): docstring and module-level prose only,
  citing landed names: header `diffRationale` (lines 14-21), module doc
  "Kernel-BF Bridge" (lines 50-73), NARRATIVE (lines 153-160),
  `typeCheck_rm_simulable` docstring (lines 444-451),
  `verified_typeCheck_bf_simulable` docstring (lines 509-540),
  `self_verification_chain` docstring (lines 578-661), and two
  back-references in the `venv_powerset_injects` /
  `no_injective_venv_byte_encoder` docstrings (lines 842-843, 912-915). The svc
  docstring no longer plans an in-place strengthening; it says the
  restatement choice is the owner's (DIRECTIVES s837) and takes no position.
* NOT edited (they sit inside proof bodies, which the task keeps
  byte-identical): the comments in the bodies of `typeCheck_rm_simulable`,
  `verified_typeCheck_bf_simulable`, and the svc body NOTE. They still name
  the RM-to-BF route; the two docstrings now say so and supersede them.

### (b) Unit 2: `PhysProof/Foundations/ItFromBit/CompilerIOFree.lean` (new, 401 lines)

Imports only `PhysProof.Foundations.ItFromBit.Compiler` (no Metatheory import,
per the spec's layering note).

| line | declaration | plain statement |
|---|---|---|
| 97 | `NoIO`, 105 `NoIOL` | instruction / program with no `.input`, `.output` at any depth |
| 122 | `noIOL_replicate` | replicating an I/O-free instruction stays I/O-free |
| 136, 139 | `not_noIO_output`, `not_noIO_input` | the predicate is not trivial |
| 145 | `step_noIO` | one step keeps I/O-freeness and the output buffer |
| 186 | `run_noIO` | a halting run of an I/O-free program leaves output unchanged |
| 205 | `noIOL_output_free` | any I/O-free program's run is `none` or `some []` |
| 252 | `noIOL_compile` | every `compile rm` is I/O-free |
| 273 | `compile_output_free` | every run of `compile rm` on every input is `none` or `some []` |
| 282 | `compile_never_emits_a_byte` | it is never `some [b]` |
| 299 | `no_compiled_machine_witnesses_byte_family` | for nonempty `α`, any `v : α → UInt8`: no `rm` makes `compile rm` the program of `∀ a, ∃ inp k, run = some [v a]` |
| 314, 318, 321 | `ioShim`, `haltRM`, `incHaltRM` | I/O glue (one `,`, one `.`) around `compile rm`; two tiny machines |
| 327 | `not_noIOL_ioShim` | the glue is outside the fragment |
| 339 | `ioShim_halt_echoes` | glued halting machine echoes every byte |
| 350 | `ioShim_witnesses_byte_family` (`-- degenerate-by-design`) | glued program witnesses the unpinned one-byte shape for every verdict |
| 360 | `ioShim_inc_example` | glued `inc R0; halt` maps 41 to 42 |

Plus `#check` lines (365-368) and four `example`s (371-390), and
`assert_pure_kernel` on the eight headline results (392-399).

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

### (c) Revised Unit 3: `PhysProof/Foundations/ItFromBit/PinnedComputation.lean` (new, 358 lines; unchanged in the fix round)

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

Plus `#check` lines (308-312), five `example`s (316-346) including the
encoder mutant control (335: under a constant encoder the gap verdict is NOT
pinned, proved), and `assert_pure_kernel` on nine results (348-356).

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
  `example` at :335 (constant encoder cannot pin the gap verdict, proved);
  the smuggling gate.
* Soundness pin (`checks/check_axioms_pin_mutants.lean`, generated by
  `checks/gen_pin_checks.py`, which copies the in-tree pin term verbatim
  from Soundness.lean so the checks test the term that is in tree):
  * live controls: the term elaborates against `type_of%
    @self_verification_chain` and against the live type spelled out;
  * twelve mutants, each first checked well-formed (`#check (... : Prop)`
    succeeds) and then shown to make the pin term fail with a type mismatch
    (`#check_failure`): A input pinned in the conclusion; B Link 1 dropped;
    C Link 2 replaced by a pinned-output form; D all three links replaced
    by unrelated Props; E all three replaced by `False`; F Link 1's
    conclusion weakened to `True`; G Link 3's fuel bound 1200 changed to
    1300; H Links 1 and 2 swapped; I a fourth hypothesis added; J
    `{h0 : False}` added before Link 1; K `[Fact False]` added after Link 3;
    L `[Nonempty VEnv]` added after Link 3;
  * the first-round defect, shown: the `fun _ _ _` form elaborates against
    mutants C, D and E;
  * the fix-round defect, shown: the typed form without the two
    `no_implicit_lambda%` wrappers elaborates against mutants J, K and L;
  * boundary control 1: Link 1 with `typeCheck env decl fuel` replaced by
    `TypeCheckResult.outOfFuel` (definitionally equal while the stub is
    constant) elaborates, as the docstring says;
  * boundary control 2: Link 1's explicit binder turned into an implicit
    one (`{h_sound : ...}`) elaborates, as the docstring says;
  * instrument control (`checks/check_axioms_pin_instrument_control.lean`):
    `#check_failure` of the pin term on the live type reports "unexpected
    success", exit 1 as expected, so `#check_failure` is informative here.
  The MetaM check in `checks/check_axioms_soundness_compiler.lean` prints
  `type=false value=false`: the certificate alone does not mention
  `self_verification_chain`, which is why the pin is needed.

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
* The statement pin is one-way and up to definitional equality: it does not
  catch a definitionally equal restatement, a link's explicit binder turned
  into an implicit one (binder information only), `typeCheck` becoming a
  real checker, a corrected statement added beside this one, or deletion of
  both the certificate and the pin.
* `PinnedComputation.lean` is not registered as the svc statement-repair spec;
  do not log it as an attempt that advances self_verification_chain.

## Relation to the open target

Target: `self_verification_chain` (Soundness.lean:662, body sorry). It stays
DEGENERATE as typed (`self_verification_chain_conclusion_degenerate`). This
branch (i) makes the two false docstring claims true and build-checked, (ii)
lands the kernel certificate that the docstring's old closure route through
`compile` cannot produce an output byte from the bare compiled image, and
(iii) lands the checker-free pinned shape with two-sided controls. None of
these closes the target; the real content (countable environment type,
checker-independent encoder, real checker `typeCheckFin`, BF-with-I/O Turing
completeness) remains open and the restatement is Mischa's decision.

## Integrator requests

1. Root imports for `PhysProof.lean` (not edited here):
   ```
   import PhysProof.Foundations.ItFromBit.CompilerIOFree
   import PhysProof.Foundations.ItFromBit.PinnedComputation
   ```
   Until they land, `bash scripts/check-orphans.sh` exits 1 on this branch
   (both modules unreachable from `PhysProof.lean`, as docs/COORDINATION.md
   expects for worker branches), and the default `lake build` target does not
   compile the new modules or their `assert_pure_kernel` footers. One
   reviewer loaded all 990 root imports plus these two in one scratch file
   (exit 0, no duplicate-declaration clash).
2. Commit title of `a3e2a92e5` overclaims (fix-round item 3). If the branch
   is squashed or its history rewritten, use the corrected title: "The
   RM-to-BF compiler can never print a byte, so no bare compiled machine can
   be the self-verification chain's program".
3. New-module review / glossary entries for `CompilerIOFree.lean`
   (dashboard id `bf_compiler_io_free`, blockedBy `bf_compiler`) and
   `PinnedComputation.lean` (id `bf_pinned_computation`, blockedBy
   `bf_gap_correctness`); both blockedBy ids exist as `@dashboard` ids
   (`Compiler.lean:2`, `GapCorrectness.lean:2`).
4. `.sorry-db` regeneration with scan + classify (not the scan alone):
   `self_verification_chain` moved from line 574 to line 662 (docstring
   growth only).
5. Follow-ups outside this task's claimed paths:
   * `Compiler.lean` docstring at `compile` (lines 384-388): "This suffices for
     demonstrating Turing completeness" overclaims; the compiler is I/O-free
     and register-capped (cite `compile_never_emits_a_byte`).
   * `DigitalPhysicsBootstrap.lean:371-377` ("Composing this with ... gives
     *full* kernel simulation") and `:390-397` (proof path step "3. Compile
     RM → BF via `compile`") name the RM-to-BF route that
     `compile_never_emits_a_byte` rules out for the bare compiler.
   * `VExpr.lean:47-50` ("hence BF-simulable. This gives
     `kernel_simulable_by_bf` a concrete proof path") makes the same route
     claim.
   * `DigitalPhysicsBootstrap.lean:222-226`, `:404-407` and `:751-752` say
     `kernel_simulable_by_bf` carries two `native_decide` compiler-trust
     axioms. Its proof now uses kernel `decide`, and `#print axioms` gives
     `[propext, Classical.choice, Quot.sound]`
     (`checks/check_axioms_kernel_simulable.out`).
   * Body comments in Soundness.lean that still name the RM-to-BF route
     (inside `typeCheck_rm_simulable`, `verified_typeCheck_bf_simulable`, and
     the svc body NOTE): left byte-identical by rule; two docstrings now say
     they are superseded. If the owner allows comment edits inside bodies,
     the svc NOTE must keep a "reopened" or "DO NOT close" marker within 35
     lines below the theorem line.
   * `.refused-escapes.json` note for self_verification_chain, the
     Papers/bootstrap copies (index.html, CHAPTER-PLAN.md,
     drafts/04-classifier.tex, drafts/06-extensions.tex, predrafting
     02-module-paths.md:67), Papers/modules/PhysProof_Foundations_Metatheory_Soundness.html:216,
     and the dashboard glossary still describe the RM-to-BF closure route or
     the pre-s647 conclusion. heartbeats.md stays unedited (historical).
   * The s1051 record listing `#print axioms self_verification_chain` as
     `[propext, sorryAx, IsDefEq]` is stale; measured now:
     `[propext, sorryAx, Classical.choice, Quot.sound, IsDefEq]`.
6. Decisions Mischa owes (unchanged by this branch): D1 restate as new
   declarations or retire the self-reference claim; D2 environment type and
   canonical encoder, separate `typeCheckFin`; D3 fund BF-with-I/O
   Turing-completeness; D4 register svc as statement-repair project #3.

## Evidence files

* `build-receipt.json`: base SHA, first-round SHA, sha256 of each changed
  file, toolchain, build commands, exit codes, last lines, `#print axioms`
  per headline.
* `detectors.txt`: the five honesty detectors, commands and relevant output,
  plus the code-identity checks.
* `checks/`: the scratch axiom/mutation check files and their outputs, run
  with the worktree's `.lake` on `LEAN_PATH` from inside a scratch run
  directory. The last line of each `.out` (`exit=N`) is appended by the
  runner, not printed by Lean.
