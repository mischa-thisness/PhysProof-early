# Research: Lean-side facts for PhysProof toolchain upgrade (2026-10-19)

## F1. Blog post "Lean Now Ships with Verified Kernels" (2026-10-15)
Source: https://leodemoura.github.io/blog/2026-10-15-lean-now-ships-with-verified-kernels/ (fetched raw via curl)
- Postmortem links: https://leodemoura.github.io/blog/2026-8-1-postmortem-for-kernel-soundness-bug-14576/ and https://leodemoura.github.io/blog/2026-8-24-postmortem-for-the-kernel-soundness-bug-hunt/
- Version: "Lean v4.35.0 comes with the lake check command." (link https://github.com/leanprover/lean4/releases/tag/v4.35.0)
- What lake check does: "exports your development and rechecks it with leanchecker, the official Lean kernel"
- Sandbox: "The whole process runs inside a sandbox. You can disable the sandbox using lake check --inadvisably-no-sandbox."
- Kernels: "Lean now ships with four additional kernels: nanoda, lean4lean, con-leche, and con-ron." URLs: https://github.com/ammkrn/nanoda_lib, https://github.com/digama0/lean4lean, https://github.com/leanprover/con-leche, https://github.com/leanprover/con-ron
- Paranoid: "You can recheck your development with all of them using the command lake check --paranoid." Also "a variant of the official kernel built with a hardened memory allocator"
- con-leche: "the first kernel for Lean written in Lean and proven consistent"; "every environment con-leche accepts has a model in set theory, following Mario Carneiro's model"; "it assumes the consistency of the set theory used in the model"; perf "executes 0.69x the instructions of the official kernel and checks the whole library in about 100 seconds using eight threads" (PERF.md https://github.com/leanprover/con-leche/blob/master/PERF.md). Proof idea: https://leanprover.github.io/con-leche/con-leche-proof-idea.html
- con-ron: Rust translation; "used Aeneas to prove that the Rust version refines con-leche's checking algorithm"
- lean4lean verification "in the next few months"
- Kernel renovation plan: issue https://github.com/leanprover/lean4/issues/14977 (Arthur Adjedj)
- Future: "We want to enable users to hook their favorite kernel into lake check"; Lean Kernel Arena https://arena.lean-lang.org/ ; "We need binary export formats and incremental checking with external checkers." ; "The current approach for external kernels does not scale to developments of this size."
- Report disagreements: contact@lean-fro.org

## F2. Postmortem Aug 1 2026: kernel soundness bug #14576
Source: https://leodemoura.github.io/blog/2026-8-1-postmortem-for-kernel-soundness-bug-14576/
- Issue https://github.com/leanprover/lean4/issues/14576 ; fix PR https://github.com/leanprover/lean4/pull/14577 ; follow-up PR #14582 ("makes the kernel check that the parameters of a nested occurrence actually behave as parameters")
- Trigger: "a bug in the kernel's handling of nested inductive types" ... "when the kernel eliminates a nested occurrence under an inductive type T with parameters Ds, and these parameters are phantom (not mentioned in constructor fields), they disappear from the generated auxiliary type and thus escape type checking."
- Reachability: "The bug is only reachable through metaprogramming, by sending the inductive declaration to the kernel directly. The frontend checks the arguments and catches the ill-typed term."  => a project is affected only if it contains a metaprogram that adds a nested-inductive Declaration directly to the kernel (bypassing elaborator) with phantom params at nested occurrence.
- Releases: "New patch releases are out." (versions not named in post)
- Other mistakes found by Daniel Selsam / OpenAI AI: PRs #14607, #14608, #14609, #14613, #14615, #14616 ("These bugs are also only reachable through metaprogramming"; "All of them were caught by nanoda"). Hardening PRs #14621, #14631, #14632.
- nanoda had a separate bug: "did not verify the type name in a projection node" (fixed a week before). lean4lean "is affected by the kernel bug, since its handling of inductives is a port of the reference implementation."
- "comparator.live now runs nanoda by default"

## F3. Postmortem Aug 24 2026: kernel soundness bug hunt
Source: https://leodemoura.github.io/blog/2026-8-24-postmortem-for-the-kernel-soundness-bug-hunt/
- Fix release: "On August 21, we released Lean v4.33.1 with bug fixes for all issues found during the kernel bug hunt." (https://github.com/leanprover/lean4/releases/tag/v4.33.1)
- Soundness (official kernel accepted False, exploited by OpenAI internal model):
  - #14613 "fix: recognize sorts as Prop up to universe normalization" (nanoda + ind-models rejected)
  - #14616 "fix: reject declarations naming the kernel's _nested auxiliary types" (nanoda + ind-models rejected)
  - #14806 "fix: make kernel is_def_eq caching order-independent" (nanoda + ind-models rejected)
  - #14807 "fix: make the kernel is_prop check require a sort" + #14843 "fix: apply #14807 fix to inductive.h" -- "The bogus proof was accepted by nanoda." lean4lean did not have this bug.
- Runtime soundness:
  - #14838 "fix: freeze objects when their reference count overflows" (RC overflow -> memory corruption -> False)
  - #14833 "fix: require GMP 6.3.0" -- "the official Lean distribution for Linux was not using the latest GMP v6.3.0, but v6.1.2, which contains a known bug"
  - "Both bogus proofs are rejected by nanoda, and any other external checker not based on the Lean runtime."
- Non-soundness / hardening: #14607 (missing check_no_metavar_no_fvar, caught at export), #14608 (universe params in mutual defs; "not a soundness bug"), #14609 (partial defs stubs unsafe; caught at export), #14615 (inductive predicates up to universe normalization; rejected valid decl), #14849 "fix: bound the size of Nat numerals computed by the kernel" (GMP 6.1.2 exploit via multi-GB numeral)
- New GitHub labels: "soundness" and "runtime-soundness"
- Threat model: "lake build does not protect users from adversarial proofs that try, for example, to corrupt memory using Lean extensions. The gold standard is comparator and external checkers" ; Validating proofs chapter https://lean-lang.org/doc/reference/latest/ValidatingProofs/#validating-proofs ; comparator https://github.com/leanprover/comparator
- 32-bit "no longer supported"
- Planned (as of Aug 24): "Starting with Lean v4.35.0, we will include the command lake check. This command will export and recheck the project using lean4checker." ; "The command lake check nanoda will export and recheck the project using nanoda." ; "lake check --paranoid will export and recheck the project using all kernels distributed with Lean" ; "We will also include comparator in the Lean distribution." ; plan for lean4checker with GMP and with mpn
- lean-inductive-models: https://github.com/nomeata/lean-inductive-models (arena name ind-models https://arena.lean-lang.org/checker/ind-models/)
- Export format: https://github.com/leanprover/lean4export
- NOTE: the postmortems do not list which Lean versions were affected nor name backport versions other than v4.33.1; see GitHub releases check below.

## F4. Lean tags & release dates (git ls-remote + GitHub API)
Source: `git ls-remote --tags https://github.com/leanprover/lean4`; https://api.github.com/repos/leanprover/lean4/releases
- Tags v4.30.x: v4.30.0-rc1 (2026-04-01), v4.30.0-rc2 (2026-04-17), v4.30.0 (2026-05-26). NO v4.30.1 / v4.31.1 patch tags exist.
- v4.31.0 (2026-06-15), v4.32.0 (2026-07-13), v4.32.1 (2026-07-22), v4.32.2 (2026-07-28), v4.33.0 (2026-08-10), v4.33.1 (2026-08-21), v4.34.0 (2026-09-14), v4.34.1 (2026-09-24), v4.35.0 (2026-10-12), v4.35.0-rc1..rc4, v4.36.0-rc1 (2026-10-14).
- => patch releases were made only on the then-current stable line (4.32, 4.33, 4.34); no backport to 4.30/4.31.

## F5. Patch release notes (soundness)
- v4.32.1 (2026-07-22) https://lean-lang.org/doc/reference/latest/releases/v4.32.1/ : "This point release fixes a soundness bug in the kernel. The issue was discovered by Patrick Hulin with the help of GPT-5.6 Sol." ; "It requires the malicious meta program to run in the same process as the kernel." ; "The recommended way to check possibly dishonest proofs using comparator is not affected by this bug." ; issue #14484 https://github.com/leanprover/lean4/issues/14484 , fix PR #14498.
- v4.32.2 (2026-07-28) https://lean-lang.org/doc/reference/latest/releases/v4.32.2/ : "The kernel's handling of nested inductive types with phantom type parameters was incomplete and bypassed the type checker." ; "The bug can be exploited even when using comparator." ; issue #14576 / PR #14577.
- v4.33.1 (2026-08-21) https://lean-lang.org/doc/reference/stable/releases/v4.33.1/ : "we encourage all users of v4.33.0 or earlier to upgrade" ; contains #14582 (non-uniform occurrences in inductives rejected), #14838 (32-bit RC overflow; "On machines with at least 18GB of free RAM"), #14833 ("makes Lean require GMP 6.3.0 or newer"; "The portable Linux releases were previously linked against GMP 6.1.2"), #14849 (Nat literal size limit "128 MB by default", env var LEAN_NAT_MAX_SIZE), #14843, #14808 (recursor verification pass, defense-in-depth), #14807 (is_prop with ensure_sort; "a non-proof field could be projected out of a value used as a Prop, and False derived"; "also accepted by nanoda"), #14806 (is_def_eq union-find cache order dependence; "A crafted input used this to build a recursor whose type and computation rule disagreed").
- v4.34.1 (2026-09-24) https://lean-lang.org/doc/reference/latest/releases/v4.34.1/ : "we encourage all users of v4.34.0 or earlier to upgrade" ; #15289 (maximal sharing panic at > INT_MAX refs; "On inputs north of 100GB"), #15288 (UB when hugely-referenced object shared between threads; "other Lean-based checkers such as con-leche might be affected"), #15241 (deletion cascades releasing frozen objects; "at least 18GB of free RAM").
- Also v4.34.1 note: "The official kernel does not use multithreading in its default configuration (as used by comparator and lake check/compare)"  <- mentions "lake check/compare"

## F6. Affected-version evidence for v4.30.0-rc1 (raw source at tag)
Source: https://raw.githubusercontent.com/leanprover/lean4/v4.30.0-rc1/src/kernel/environment.cpp and .../type_checker.cpp
- add_opaque at v4.30.0-rc1 lacks `check_no_metavar_no_fvar` (lines 211-222: `check_constant_val(...); expr val_type = checker.check(v.get_value(), ...)`) => #14484 (fixed by PR #14498, v4.32.1) present in v4.30.0-rc1.
- is_prop at v4.30.0-rc1: `return whnf(infer_type(e)) == mk_Prop();` (line 327-329) => old syntactic check (#14613 "up to universe normalization" and #14807 "require a sort") present in v4.30.0-rc1.
- `m_st->m_eqv_manager.is_equiv` / `add_equiv` (lines 741, 1136) => union-find def-eq cache (#14806) present in v4.30.0-rc1.
- Issue #14484 https://github.com/leanprover/lean4/issues/14484 : "The checked kernel path for `Declaration.opaqueDecl` does not reject free or metavariables in the declaration body." Trigger: `run_meta addDecl <| .opaqueDecl {... value := .fvar ...}`. Reproducer shows "'assumptionFreeFalse' does not depend on any axioms".
- Issue #14576 https://github.com/leanprover/lean4/issues/14576 title "Kernel accepts wrong-structure projections, allowing an axiom-free proof of False"; reproducer uses `addDecl <| .inductDecl ...` from a `meta def` command elaborator, i.e. raw kernel Declaration.
- PR #14498 labels: 'backport releases/v4.32.0', 'backport releases/v4.33.0' (no 4.30/4.31 backport). PR #14498 body: "Because the export format used by comparator cannot even express an fvar, the 'gold standard for validating proofs' is – luckily – not affected." ; "This bug can only be exploited by meta programs running in the same process."
- PR #14577 (2026-07-28) "When eliminating a nested occurrence `I Ds is`, the parametric arguments `Ds` are dropped from the generated auxiliary types, so they used to escape type checking."
- Which release contains which fix (grep of release notes pages): v4.33.0 notes list #14498 #14576/#14577 #14607 #14608 #14609 #14613 #14615 #14616 #14621 #14631 #14632; v4.34.0 notes list #14582 #14806 #14807 #14808 #14833 #14838 #14843 #14849 (also backported into v4.33.1); v4.35.0 notes list #15241 #15288 #15289 (also in v4.34.1). v4.30.0/v4.31.0/v4.32.0 notes contain none of them.
- GitHub labels: `soundness` = #14806, #14807, #14843; `runtime-soundness` = #14833, #14838, #14849, #15241, #15289 (https://api.github.com/repos/leanprover/lean4/issues?labels=soundness&state=all). 15241/15288/15289 labeled 'backport releases/v4.34.0','backport releases/v4.35.0'.
- No GitHub security advisories published for leanprover/lean4 (API returned 0).
- CONCLUSION (inference from source): v4.30.0-rc1 IS affected by all listed kernel/runtime bugs; first release containing all fixes from both postmortems = v4.33.1; first containing also the Sept runtime fixes = v4.34.1 / v4.35.0. No 4.30.x/4.31.x patch releases exist.

## F7. Local v4.35.0 toolchain contents (installed at ~/.elan/toolchains/leanprover--lean4---v4.35.0, 3.0G)
- bin/: cadical clang con-leche (17.6MB) con-ron (2.9MB) lake lean lean4lean (36.9MB) leanc leanchecker leanchecker-paranoid (8.9MB) leanexport leanir leanmake leantar llvm-ar nanoda_bin ld.lld
- => kernels are BUNDLED in the toolchain (not fetched). No `comparator` binary in bin/. No lean-inductive-models binary visible.
- NOTE: the PhysProof worktree currently has uncommitted edits: lean-toolchain -> leanprover/lean4:v4.35.0 and lakefile mathlib rev -> v4.35.0 (someone else's in-progress change; not touched by me).

## F8. `lake help check` from installed v4.35.0 toolchain (PRIMARY SOURCE)
Command: ~/.elan/toolchains/leanprover--lean4---v4.35.0/bin/lake help check ; `lake --version` = "Lake version 5.0.0-src+eb6cafb (Lean version 4.35.0)"
- Usage: "lake check [--from-export <FILE>] [--paranoid] [--inadvisably-no-sandbox]"
- "Builds the default build targets, exports them, and replays the result through the kernel, erroring on any use of non-standard axioms."
- Sandbox: "inside a `bwrap` sandbox, and none of its `.olean` files is ever loaded into Lake's own address space. `bubblewrap` is required, and needs either unprivileged user namespaces or to be installed setuid root."
- "The project has to carry a `lake-manifest.json`, because dependencies are resolved inside the sandbox and it cannot write to the project directory."
- --from-export=<file>: "check this export, instead of building and exporting the project"; takes "an NDJSON export as generated by `leanexport`"
- --paranoid: "also run all external checkers bundled with Lean besides Lean's own kernel: `leanchecker-paranoid`, `lean4lean`, `nanoda`, `con-leche` and `con-ron`"
- --inadvisably-no-sandbox: "disable the built-in sandbox. This can compromise the result fully and is only advised for expert users."
- Exit codes: 0 accept + "only the permitted axioms"; 1 "a checker rejects it, an axiom is not permitted, or a build did not succeed"; 2 "could not start: `bwrap` is missing, the project has no `lake-manifest.json`, or it has no default targets"
- Env: "COMPARATOR_BWRAP sandbox executable (default: `bwrap` on PATH)"
- "The exporter is always the `leanexport` of this toolchain, and deliberately not configurable: the export format has to match the compiler that produced the `.olean` files being exported."
- No target-selection flag in help (only "default build targets").

## F9. `lake check` implementation (v4.35.0 toolchain source, PRIMARY)
Files: ~/.elan/toolchains/leanprover--lean4---v4.35.0/src/lean/lake/Lake/CLI/Check.lean, .../Lake/CLI/Main.lean, .../Lake/Check/Axioms.lean, .../src/lean/LeanExport/Basic.lean (authors Henrik Böving)
- SCOPE (Main.lean `checkExport`): "Resolves the default targets to modules, builds them, and dumps the export of everything in scope." Code: `let mods ← ws.runBuild ws.root.defaultModules.fetch ...; let env ← Lean.importModules (mods...) {}; LeanExport.dumpEnv env`
  - dumpEnv: "Exports `constants?` from `env`, or every non-internal constant in scope if none are given." "Each constant is dumped with its dependencies, so the export is closed under them either way."
  - => export = ROOT package's default-target modules + their ENTIRE import closure (Lean core, Std, Batteries, Mathlib, QuantumInfo fork ...). Every kernel re-checks all of it.
  - dumpConstant: `if (declar.isUnsafe && !(← get).exportUnsafe) ... return` => unsafe decls skipped unless --export-unsafe.
- AXIOMS (Check.lean): `def standardAxioms : Array Lean.Name := #[``propext, ``Classical.choice, ``Quot.sound]`; `checkUsedAxioms`: "Reports the axioms the checked modules rest on, and rejects any beyond `standardAxioms`." Error text: s!"Axiom '{ax}' is not permitted; it is used by '{ref}'". `usedAxioms` iterates `env.constOrder` = EVERY constant in the export (not just root package), so any non-standard axiom referenced anywhere in closure fails the run (exit 1). NO flag to extend the permitted list for `lake check` (only `lake comparator` has `permitted_axioms` in comparator.json).
  - => sorryAx, user `axiom` decls, `Lean.ofReduceBool`/`Lean.trustCompiler`, and native_decide aux axioms all => "not permitted" => exit 1. Order in checkProject: `runKernels exportPath` first, then `checkUsedAxioms` (kernel verdicts are printed before the axiom error).
  - External kernels are run with JSON config: "permitted_axioms": standardAxioms, "unpermitted_axiom_hard_error": false, "num_threads": 4, "nat_extension": true, "string_extension": true.
- KERNELS (`bundledKernels`): "Lean paranoid" = leanchecker-paranoid --silent --from-export; "lean4lean" = lean4lean --import; "nanoda" = nanoda_bin <config>; "con-leche"; "con-ron". Builtin: leanchecker --silent --from-export (run last). Resolved from `lean.binDir` => bundled in toolchain.
- SANDBOX (buildSandboxArgs): bwrap with `--ro-bind / /`, `--tmpfs /home /root /run/user /tmp`, `--clearenv`, `--unshare-all`, `--die-with-parent`, `--new-session`; network (`--share-net`) only for dependency resolution (`lake env`/`lake resolve-deps`); only `.lake` writable; /run and /var masked with tmpfs. Non-Linux: "`lake {cmd}` sandboxes the code it checks with `bwrap`, which needs Linux namespaces." => fails on macOS unless --inadvisably-no-sandbox. Needs `git` and `env` on PATH.
- --inadvisably-no-sandbox prints "WARNING: Sandbox disabled, this run is not trustworthy."
- Builds happen INSIDE sandbox via `lake build` default targets; `.lake` writable so existing build artifacts/olean cache are reused (inference: a pre-built .lake avoids a full rebuild; Mathlib cache must already be in .lake since network is off during build).

## F10. Export format version (v4.35.0 leanexport)
Source: ~/.elan/toolchains/leanprover--lean4---v4.35.0/src/lean/LeanExport/Basic.lean lines 432-450
- metadata: exporter `("name", "lean4export"), ("version", "3.1.0")`; format `("version", "3.1.0")`; NDJSON ("Writer for the Lean 4 NDJSON export format"; spec in `doc/dev/export_format.md`).
- leanexport now lives in the lean4 repo (toolchain bin/leanexport), options --export-mdata, --export-unsafe, --ignore-missing.

## F11. native_decide axioms
Source: v4.35.0 src/lean/Lean/Meta/Native.lean; and https://raw.githubusercontent.com/leanprover/lean4/v4.30.0-rc1/src/Lean/Meta/Native.lean
- Both versions: `let auxAxiomName ← mkAuxDeclName <| `_native ++ tacticName ++ `ax` ; `Declaration.axiomDecl { ... type := mkApp3 (mkConst ``Eq [1]) (mkConst ``Bool) e (mkConst ``Bool.true) ... }` — "asserting the result of that computation as an axiom towards the logic." => native_decide/bv_decide proofs rely on a per-use axiom `e = true`, not Lean.ofReduceBool. v4.30.0-rc1 already does this.
- Under lake check these are non-standard axioms => rejected (exit 1).
- v4.30.0-rc1 toolchain bin (local): cadical clang lake ld.lld lean leanc leanchecker leanir leanmake leantar llvm-ar — NO leanexport, NO external kernels.

## F12. v4.35.0 release notes — lake check / comparator section
Source: https://lean-lang.org/doc/reference/latest/releases/v4.35.0/ (2026-10-12; "For this release, 214 changes landed.")
- Highlights: "The main new feature of Lean 4.35.0 is vcgen" ... "It also adds lake check and lake comparator, which check a project with Lean's kernel and, if requested, with several independent kernels that now come with the toolchain." ... "Decidable has a new definition based on Bool"
- "#14990 adds lake check, which builds the default targets of the current project, exports them, replays the export through the kernel, and fails if anything uses an axiom other than the standard ones."
- "#14885 and #15146 add lake comparator"; config comparator.json (#15147)
- "built and exported inside a bubblewrap sandbox that hides the user's home directory and only gives network access to dependency resolution (#15005), and the kernel runs in a separate process (#15055). The sandbox is currently only available on Linux."
- Bundled: lean4lean (#15048), nanoda (#15099), con-leche (#15130), con-ron (#15153), leanchecker-paranoid "built with a hardened memory allocator" (#14884). --paranoid (#15145): "accept the project only if every one of them does"
- `lake check # Lean's kernel, standard axioms only` / `lake check --paranoid # ...and every bundled external checker`
- --from-export (#15157); "leanchecker itself also gained a --from-export flag (#15050)"
- REMOVAL: "#14953 removes Lean.reduceBool, Lean.reduceNat and the Lean.trustCompiler axiom, which had been deprecated since February." ; "Since Lean.trustCompiler was referenced from the definitions of Lean.reduceBool and Lean.reduceNat, it looked used in every environment that imported them, which made whole-environment axiom checks such as lake check less meaningful."
  => In v4.35.0 the reduceBool/ofReduceBool path no longer exists; native_decide uses per-use `_native...ax` axioms (F11). So external kernels never see reduceBool from a v4.35 export.
- Runtime fixes #15241 #15289 #15288 "also backported to v4.34.1".

## F13. v4.35.0 other breaking-ish items (same notes page)
- "#8309 changes the definition of Decidable: instead of an inductive type with the constructors isTrue and isFalse, it is now a structure that stores a Bool together with a proof that this Bool reflects the proposition." ; "Decidable.isTrue and Decidable.isFalse still exist and can still be used as patterns in match, so most existing code keeps working." ; "The recommended way to write such instances is now with decidable_of_bool or decidable_of_iff."
- "#14937" rwa redesigned: "rwa [rules] at h rewrites h and then closes the main goal using h itself, rather than any matching assumption" ; "The forms rwa [rules] at h₁ h₂ and rwa [rules] at * are deprecated" ; linter.unnecessaryRwa
- "#14854" constructor warns when >1 constructor fits; "constructor!" keeps old behavior.
- mvcgen deprecated in favour of vcgen (needs `set_option experimental.vcgen true`).
- #14953 removal of Lean.reduceBool/Lean.reduceNat/Lean.trustCompiler (see F12).
- #14899 adds `recall` command from Mathlib to core (potential name clash for Mathlib's own `recall` — handled by Mathlib bump).

## F14. v4.31.0 breaking changes CONFIRMED
Source: https://lean-lang.org/doc/reference/latest/releases/v4.31.0/ (2026-06-13 per notes TOC; GitHub release 2026-06-15; "305 changes landed")
- Transparency theme: "it lands a large, coordinated effort to make definitional-equality checking properly respect transparency levels"
- Migration quote: "the most common fixes are to scope set_option backward.defeqAttrib.useBackward true in over the affected declaration, switch simpa using to simpa using!, mark the relevant constants @[implicit_reducible], or add the now-required projections explicitly to simp/dsimp calls."
- "#13807 makes the application elaborator beta-reduce arguments ... Breaking change: some tactic proofs may need unnecessary steps removed, e.g. dsimp only steps"
- "#13243 no longer applies a structure's default values when elaborating structure instance notation in patterns ... Breaking change: such patterns may now report "field missing" errors and need the missing fields supplied or a .. added."
- "#13476 filters assigned metavariables before computing apply/rewrite subgoal tags ... Breaking change: scripts relying on the previous tag names (e.g. case h => … after funext) may need updating."
- "#13030 ... Breaking metaprogramming change: level pretty printing should use delabLevel or MessageData.ofLevel"; "Some tests needed maxHeartbeats raised 20–50%"
- "#13627 renames UInt8.ofNatTruncate to UInt8.ofNatClamp"; "#13516 ... code referring to Opaque without open Lake must be updated."
- New do elaborator opt-in in 4.31: "set_option backward.do.legacy false"
- Lake builtin lint flags --builtin-lint, --builtin-only, --clippy, --lint-all, --lint-only, @[builtin_nolint] (later changed in 4.32)
- LLVM 19 -> 22 (#13545)

## F15. v4.32.0 breaking changes CONFIRMED
Source: https://lean-lang.org/doc/reference/latest/releases/v4.32.0/ (2026-07-13; "102 changes landed")
- "#13305 makes the new do elaborator (introduced as experimental in v4.31.0) the default by flipping backward.do.legacy to false. The legacy elaborator remains available via set_option backward.do.legacy true."
- Breaking list: "do notation now requires a Pure instance, not just Bind. The arms of do match are non-dependent by default — write do match (dependent := true) to recover the legacy term-match expansion. try/catch no longer accepts a body whose result type matches the surrounding expected type only via coercion. Unreachable code now triggers a warning instead of an error. The syntax let pat := rhs | otherwise now scopes over the doSeq that follows."
- "#13912 ... return e inside (← do …) or (← try … catch …) now early-returns from the enclosing do block."
- "#13893 (Lake lint): the --extra, --lint-all flags and @[builtin_nolint] attribute are removed."
- "#13798 (Std.Time): DateTime (tz : TimeZone) is removed"; "#13908: Lean.RBMap and Lean.RBTree are deprecated."
- Perf: "#13928 reduces the time to import Mathlib by approximately 10%"

## F16. v4.33.0 (2026-08-10) — kernel soundness table + breaking changes CONFIRMED
Source: https://lean-lang.org/doc/reference/latest/releases/v4.33.0/ ("208 changes landed")
- Kernel section: "Some of the soundness bugs can only be exploited from a malicious meta program running in the same process (which is already known to be unsafe). Others survive the export format and affect proof checking via comparator too, unless external checkers like nanoda are used as well."
  - "PR #14498 guards against free variables in opaque values. Soundness bug, but not affecting users of comparator."
  - "PR #14577 typechecks arguments to phantom parameters of nesting inductives. Soundness bug, affecting users of comparator."
  - "PR #14607 adds more checking against free variables. Possible soundness issue, not affecting comparator."
  - "PR #14608 ... Not a known soundness issue, as it only affects declarations marked as partial or unsafe."
  - "PR #14609 fixes a soundness issue in the module system. Does not affect users of comparator."
  - "PR #14613 recognize level expressions that may normalize to Prop. Soundness bug, affecting users of comparator."
  - "PR #14615 ... Not a soundness bug."
  - "PR #14616 rejects names using _nested ... Soundness bug, but not affecting users of comparator."
  - "#14621 / #14631 / #14632 / #14633" hardening.
- Breaking: "#13895 enables backward.isDefEq.respectTransparency.types by default" ; "Migration: set_option backward.isDefEq.respectTransparency.types false restores the old behavior." ; "The symptom of a breakage is a lemma that simp, grind, or another tactic stops applying" ; "For auto-generated lemmas ... (in Mathlib, those from @[simps] and @[reassoc]), the fix usually belongs where the lemma is generated"
- "#13637 splits the old instances transparency in two, giving none < reducible < instances < implicit < default < all. @[implicit_reducible] no longer carries the side effects of @[instance_reducible]"; new tactic with_implicit.
- "#13956 bounds kernel type checking by maxRecDepth rather than the physical stack ... Deeply recursive code may need a set_option maxRecDepth bump."
- "#14091 changes Float.lt and Float.le from Float → Float → Prop to Float → Float → Bool"; Float no longer opaque (#14079 Float.Model)
- "#14241 makes bv_decide use ext_iff lemmas for structure equality"; "#14290 ... simp calls should now use int_toBitVec_meta"; namespace moves "Int.Linear to Int.Internal.Linear (#14255), IO.AsyncList to Lean.AsyncList (#14263)"; "Nat.ne_of_gt is now protected (#14216)"; #14372 initializer FFI change.

## F17. v4.34.0 (2026-09-14) highlights + breaking changes
Source: https://lean-lang.org/doc/reference/latest/releases/v4.34.0/ ("159 changes landed")
- "Lean 4.34.0 focuses on the kernel: three soundness issues, found with AI adversarial testing, have been analyzed and fixed" (#14806, #14807(+#14843), #14838) ; "they matter when checking proofs that arrive from an untrusted source, not for a development that only elaborates its own code." Hardening #14808, #14582 ("only declarations built with addDecl directly are affected"), #14849 (Nat 128 MB; LEAN_NAT_MAX_SIZE), #14833 (GMP 6.3.0; "-DUSE_GMP=OFF ... and -DFORCE_GMP=ON are the two escape hatches").
- Breaking: "#14501 establishes ite and dite as the spelling ... if_pos and if_neg are now ite_eq_left and ite_eq_right, and dif_pos/dif_neg are dite_eq_left/dite_eq_right. Migration: the old names remain as deprecated aliases" (=> deprecation warnings, not errors)
- "#14462 renames Nat.div_eq to Nat.div_eq_ite and Nat.mod_eq to Nat.mod_eq_ite" (deprecated aliases; but Nat.div_eq is freed for a different lemma => uses of old Nat.div_eq could silently change meaning/fail)
- "#14215 turns @[bv_normalize] into a Sym.simp set"
- "#14391 moves Lean.Environment.replay to Lean.Kernel.Environment.replay" (affects proof-checker tooling / scripts using replay; deprecated alias)
- "#14523 deprecates letFun"; "#14538 moves eq_false_of_ne_true into the Bool namespace"; "#14412 removes the unused s : ε parameter from ExceptCpsT.runK" (no alias)
- "#14294 drops @[implicit_reducible] from String.toList, making it semireducible"
- Perf: "#14520 fixes an exponential blowup in instantiateMVars ... one Mathlib module dropped 26G instructions (-55%)"
- #14788 Bool.and/or/not redefined via Bool.rec.

## F18. v4.35.0 Breaking Changes section (full)
Source: https://lean-lang.org/doc/reference/latest/releases/v4.35.0/
- "#14624 fixes #9077, in which instance synthesis could see through a type synonym. During instance search, a metavariable for an instance-implicit argument is now only assigned a value of the expected type, up to instance transparency." ; "#14583 makes unification try its remaining heuristics before giving up with a stuck exception." ; "Migration: set_option backward.isDefEq.respectTransparency.instanceSearchTypes false restores the old instance search behavior, and set_option backward.isDefEq.throwOnStuckAfterApp true the old unification behavior. In Mathlib, the affected declarations use the first option"
- "#8309 changes the definition of Decidable" ; "#14937 changes the behavior of rwa ... rwa [rules] at h now fails if the rewritten h does not close the goal" ; "#14854 makes constructor warn when several constructors match"
- "#14727 removes the Lean.Grind.ToInt type class hierarchy ... removes many BitVec and UIntN E-matching lemmas from the default grind set ... removes [grind ext] from Fin.ext."
- "#14953 removes Lean.reduceBool, Lean.reduceNat, Lean.ofReduceBool, Lean.ofReduceNat and Lean.trustCompiler. Migration: use native_decide, or Lean.Meta.nativeEqTrue in metaprograms."
- "#14874 deprecates mvcgen and mvcgen? in favor of vcgen." ; "#15141 makes lake cache put-staged require an explicit revision" ; "#15054 changes the precedence of range notation" ; "#14350" singleton-notation indentation ; "#15019 removes the withPosition marker from the bodies of macro and elab declarations" ; "#15020" SepArray coercions ; "#14890 swaps the names of Dyadic.not_lt and Dyadic.not_le"

## F19. v4.36.0-rc1 status
Source: https://lean-lang.org/doc/reference/latest/releases/v4.36.0/ ; GitHub release v4.36.0-rc1 published 2026-10-14T18:30:03Z (prerelease)
- Notes page: "These release notes describe a release candidate, not the final release. They may be incomplete and are subject to change." ; "For this release, 216 changes landed." No Highlights / Breaking Changes section yet. Notable: many grind kernel-rejected-proof fixes (#15478, #15475, #15448, #15363), "#15581 redefines the order on String to be the lexicographic order of the UTF-8 encoding", "#15559 stops a module from exporting constants such as foo.eq_1 when they were realized only inside a proof", "#15628 makes Lean.Json.parse reject JSON objects that contain the same key twice".
- Expected v4.36.0 date: NOT officially stated in sources found. Cadence inference: v4.34.0-rc1 2026-08-10 -> v4.34.0 2026-09-14; v4.35.0-rc1 2026-09-15 -> v4.35.0 2026-10-12; so v4.36.0 ~ mid-November 2026 (INFERENCE).

## F20. lean4export (standalone repo) revisions/format
Source: `git ls-remote --tags https://github.com/leanprover/lean4export` ; raw Export.lean at tags
- lean4export HAS a tag `v4.30.0-rc1` (lean-toolchain at that tag = "leanprover/lean4:v4.30.0-rc1"), also v4.30.0, v4.31.0 ... v4.35.0, v4.36.0-rc1; HEAD df81913e.
- Format version: https://raw.githubusercontent.com/leanprover/lean4export/v4.30.0-rc1/Export.lean lines 416-424: exporter `("version", "3.1.0")`, format `("version", "3.1.0")` — SAME as v4.35.0 tag and master and as the toolchain-bundled leanexport (F10).
- diff v4.30.0-rc1 -> v4.35.0 Export.lean: only adds `--ignore-missing` and changes skip rule to `((declar.isUnsafe || declar.isPartial) && !(← get).exportUnsafe)` (v4.35 also skips partial defs by default).
- README (master): "lake env ../.lake/build/bin/lean4export Mathlib > out.ndjson" ; "This exports the contents of the given Lean module ... and its transitive dependencies." ; options --export-unsafe, --export-mdata. Format spec: format_ndjson.md in repo.

## F21. con-leche README (PRIMARY)
Source: https://github.com/leanprover/con-leche (raw README.md at master; HEAD 103562ba); lean-toolchain = "leanprover/lean4:v4.35.0"
- "an external checker for the Lean theorem prover that is proven (in Lean) to be consistent in that it does not accept a proof of False." ; Status: "I consider it production ready."
- Design: own term representation ("does not rely on Lean's `Lean.Expr`"); "uniform strategy for handling inductive types, including mutual and nested, based on a positivity analysis. It does not perform the nested-to-mutual reduction"; "In anticipation of lean4#14896, theorem bodies are opaque. A k-rule like hack for `And` allows processing proofs built by Lean versions before that change."; "Accelerated Nat operations are performed using Lean's `Nat` type."
- AXIOMS: "It accepts only the three standard Lean axioms in the input stream." ; "it silently *ignores* the `sorryAx` axiom declarations from the standard library, but will complain it is actually used. The (deprecated) `trustCompiler`, `ofReduceBool` and `ofReduceNat` axioms are replaced with simple definitions of the same type." ; "The checker (at the moment) will reject any other axiom."  => user-declared axioms and native_decide `_native...ax` axioms => con-leche REJECTS the export.
- Phases: parsing, installing, checking; parallel `--jobs`. `--trusted` mode omits "certification tax" checks.
- Main Corollary `no_False_declaration` (ConLeche/MainTheorem.lean): an export containing `theorem … : False := …` will not be accepted. "The meaning of `False` is hard-coded".
- Main Theorem `model_exists ... (accepted : checkDecls .verified pins ds = .ok env) : Nonempty (Model V env)` — "every accepted environment has a model in a suitable set theory"; "every accepted theorem's statement is true in the model." Model does NOT contain delta/iota equations.
- Not covered / to check by hand: Main Theorem "does not cover the parser"; parser faithfulness is via `@[csimp]` equivalence to naive parser and covered by the Main Corollary; preparePrelude_perm; checkDecls_consts; the IO driver (`main`, `run`) is unverified ("You are invited to follow the `main` function").
- Set theory assumption: "ZF without infinity and choice (extensionality, pairing, union, power set, regularity, replacement) plus an ω-chain of Grothendieck universes `univ 0 ∈ univ 1 ∈ …`, stated in Tarski's form. Choice is inherited from Lean as the meta-logic." Instantiated on Mathlib ZFSet from "the ω-many-inaccessible-cardinals hypothesis of Carneiro's consistency analysis in lean4lean-model" (theorem `carneiro_implies_conleche`, bridge/lean4lean-model).
- Trust in runtime: "Bugs in the Lean runtime support for `Nat` can lead to unsoundness here." Nat ops: "When functions like `Nat.add` are declared it checks if the definition is defeq to the expected definition (embedded at build time ...)." "The checker embeds versions of these definitions from different toolchain releases to be able to accept proofs from more than just its own toolchain."
- Uses runtime-info functions (withPtrAddr, RC peeking) with proofs; anticipates `withExclusive` RFC #15235.
- Proof idea doc: https://leanprover.github.io/con-leche/con-leche-proof-idea.html

## F22. con-leche PERF.md (PRIMARY)
Source: https://github.com/leanprover/con-leche/blob/master/PERF.md (date 2026-10-13; commit a0f1865a; built with "Lean v4.35.0-rc3")
- Inputs: "The streams are Lean **v4.33.0** exports, read unchanged by both checkers" (=> con-leche built on 4.35 checks exports from an OLDER Lean, v4.33.0). mathlib-full = lean4export at 15f6055 over Mathlib at mathlib4 6f1ef4e5: "6 069 002 157 bytes, 107 820 903 lines, 691 203 declaration records".
- Machine: "AMD EPYC 9455 48-Core Processor, 96 cores, 125 GB RAM"
- instructions:u mathlib-full: official v4.33.0 10.26 T; trusted 6.40 T; verified 7.05 T; "0.62×" / "0.69×".
- Mathlib wall/RSS (single worker): official v4.33.0 "28.9 min", 11.44 GiB; trusted 9.8 min; verified 10.7 min; 4.27 GiB.
- Parallel (verified): mathlib-full `--jobs=1` 14.7 min, `--jobs=4` 3.1 min, `--jobs=8` 100 s; peak RSS 4.27/4.67/4.74 GiB at 1/4/8 workers; "Each worker thread reserves about 1 GiB of address space".
- Exit codes: "0 accept, 1 reject, 2 decline, 3 error."
- "Every cell accepts" on all of Mathlib.
- Allocator/RC = 45-48% of con-leche instructions.

## F23. con-leche cross-toolchain support (pins)
Source: https://github.com/leanprover/con-leche/blob/master/pins/README.md and pinners/README.md
- Pin dumps committed: pins/leanprover-lean4-nightly-nightly-2026-09-10.json (matches repo toolchain v4.35.0), pins/leanprover-lean4-v4.33.0.json, pins/leanprover-lean4-v4.34.0-rc2.json, prelude pins/leanprover-lean4-v4.35.0.prelude.ndjson.
- Pinned ops: "Nat.div, Nat.mod, Nat.gcd, Nat.shiftLeft, Nat.shiftRight, Nat.land, Nat.lor, Nat.xor"; "a mismatch declines (exit 2), never accepts silently."
- KEY QUOTE: "So one binary — built on the repository toolchain — accepts the exports of every toolchain it carries a variant for (and of the toolchains in between whose definitions did not drift: the v4.33.0 variant accepts v4.29.0 … v4.33.1 exports; v4.34.0-rc2 renamed the `if_pos`/`dif_pos`/`Nat.div_eq` family the certificate blobs cite and needs its own; the nightly variant covers lean4 master since the `Decidable` rewrite, and also v4.35.0"
  => a v4.30.0-rc1 export falls in the v4.29.0…v4.33.1 range covered by the v4.33.0 variant (INFERENCE: v4.30.0-rc1 specifically not named; whether rc's are in the CI matrix unknown).
- Prelude: basis blocks Eq, Nat, PUnit, Empty, False, Quot (+Quot.sound), Bool, And — "have not changed across the supported toolchains"; "a stream's `And` that is not the toolchain's is rejected".
- "Trust does not rest on these files ... A corrupted or tampered dump therefore fails its certificate check and the stream **declines** — it cannot produce a wrong accept."

## F24. con-leche cross-toolchain CI matrix + reduceBool handling
Source: https://github.com/leanprover/con-leche/blob/master/.github/workflows/natop-matrix.yml ; scripts/natop-matrix.sh ; scripts/README.md
- Matrix covers "every non-prerelease `leanprover/lean4` tag at or above the floor [v4.29.0], plus the single newest `-rc` prerelease, plus the newest `leanprover/lean4-nightly` release." Stable = hard-fail. => v4.30.0 (stable) is tested; v4.30.0-rc1 is NOT in the matrix.
- Exporter for old toolchains: "for older toolchains the script builds github.com/leanprover/lean4export at the matching tag" ; "Lean ships `leanexport` in its own `bin/` since lean4#14885 (2026-08-28) ... in releases after v4.34.0-rc2."
- Floor v4.29.0: "v4.28.0 and v4.28.1 decline, and over a single name" (WellFounded.Nat.fix._proof_2 spelling).
- TrustPins: "the two compiler-trust opaque values `Lean.reduceBool` / `Lean.reduceNat` (`ConLeche/Kernel/TrustPins.lean`)" ; "the checker pins those opaques to the identity only when a stream declares them" ; README: "The (deprecated) `trustCompiler`, `ofReduceBool` and `ofReduceNat` axioms are replaced with simple definitions of the same type." => in con-leche, a proof via ofReduceBool must be validated by the checker reducing the Bool itself (reduceBool c ≡ c), i.e. no trust in compiled code (INFERENCE from "pins ... to the identity").
- Drift warning: "a stream exported by a DIFFERENT toolchain than the one the checker was built with is accepted only as long as upstream has not respelled the operation."

## F25. con-ron (PRIMARY)
Source: https://github.com/leanprover/con-ron README.md + OVERVIEW.md (HEAD 4c9eaf78)
- "con-leche in Rust"; "written by AI under supervision from Joachim Breitner"
- Method: Lean "twin" of con-leche's pure algorithm with Rust-like data structures; "Theorem 1: the twin refines con-leche" (simulation, "(partially) correct"); "Theorem 2: the Rust refines the twin" via Aeneas-generated model; composed into `model_exists` and `no_False_declaration` (proof/ConRon/Capstone.lean).
- Caveats: "Not covered by these theorems is the main driver (i.e. reading the input file and scheduling threads)"; "This is not a high assurance verification effort, given the reliance on Aeneas as a Rust-to-Lean translator." Premises (OVERVIEW §3.1): call order of extracted functions (h1..h5) "trusted"; file handle returns bytes in order "trusted"; `--pins FILE` and `--no-pins` "are outside the theorems"; "a `--trusted` run is outside the theorems"; §8 lists translator, compiler, hand-written models of what Aeneas cannot translate.
- Perf (OVERVIEW §9, snapshot 2026-10-05, exports made with Lean 4.35.0-rc3; Mathlib 703 103 decls): con-ron 1 worker Mathlib 3 848 G instr, 7.26 GB peak RSS; 8 workers 3 861 G, 7.55 GB; Init 21.8–22.0 s (1 worker) / 5.4–5.6 s (8 workers). con-leche 1 worker Mathlib 8 853 G, 7.31 GB. "nanoda, one worker ... aborted: memory cap (27 GiB) | 27.67 GB" on Mathlib.
  => nanoda (one of the --paranoid kernels) exceeded a 27 GiB memory cap on full Mathlib in this measurement (its default serial config).

## F26. Lean Kernel Arena (PRIMARY: https://arena.lean-lang.org/ and https://arena.lean-lang.org/results.json, meta timestamp "2026-10-15 17:30:35 UTC", arena git 315f24d4; repo https://github.com/leanprover/lean-kernel-arena)
- Tests: 234; export format versions: {'3.1.0': 232, '0.1.0': 2}; Lean versions of test exports: {'4.34.1': 215, '4.29.1': 16, '4.33.0': 1, '4.34.0': 1, '4.34.0-rc2': 1} => checkers routinely consume exports from Lean 4.29.1 … 4.34.1 (format 3.1.0).
- Checker invocations: con-leche `--verified --jobs=4 "$IN"`; con-ron `--verified --jobs=4`; lean4lean `--import "$IN"`; nanoda `nanoda_bin config.json < "$IN"`; ind-models `lean-inductive-models --quiet --type-check-input --no-output`; official `kernel "$IN"` (v4.34.1).
- Mathlib test (Lean 4.34.1 export, 5.8 GB): official wall 3995 s, 10.7 GB RSS, 11.61 T instr; lean4lean 3947 s, 12.4 GB, 13.96 T; ind-models 1917 s, 6.3 GB; nanoda 582 s wall (cpu 1962 s), 6.4 GB, 5.62 T; con-leche 224 s wall (cpu 887 s, 4 jobs), 5.5 GB, 7.92 T; con-ron 164 s wall (cpu 487 s), 7.1 GB, 3.49 T. All "accepted correct".
- Leaderboard (⏱️ virtual CPU time @6 Ginstr/s, 🧠 RSS): con-ron 9.7 m/6.6 GB; nanoda 15.6 m/6.0 GB; con-leche 22.0 m/5.1 GB; official v4.34.1 32.3 m/9.9 GB; ind-models 34.1 m/5.9 GB; lean4lean 38.8 m/11.6 GB. Other kernels listed: sokonanoda, mathgraph, nanoclo, nanobruijn, lazylean, tenet-jvm, eink0rn, tenet, tenet-hs, lean4cobol, evmlean, mini, overfull, canonical-min (27 checkers).
- con-leche / con-ron DECLINES (exit 2) in arena: `cedar` (a real accepted-by-official proof development, 832 MB, Lean 4.34.1) declined with "non-standard axiom [at axiom _private.Cedar.Thm.SymCC.Data.Ext.0.Cedar.Thm.msPerDay_toInt._native.native_decide.ax_1_1 ...]"; tests with `axiom foo`/`aType`/`aProp` declined "not implemented yet: non-standard axiom (foo)"; `tutorial/140_falseFromUnsafe` "declined: definition with safety 'unsafe'"; `tutorial/141_falseFromPartial` "declined: definition with safety 'partial'".
  => CONFIRMED: con-leche/con-ron cannot check ANY export containing user axioms or native_decide axioms; they decline rather than reject.
- nanoda declines on non-contiguous back-references ("Back-refs must be continuous").

## F27. Old-toolchain exports vs `lake check --from-export` axiom gate
Sources: https://raw.githubusercontent.com/leanprover/lean4/v4.30.0-rc1/src/Init/Core.lean (lines ~2378-2437); v4.35.0 Lake/Check/Util.lean
- v4.30.0-rc1 Init: `axiom trustCompiler : True` (deprecated since 2026-02-01); `opaque reduceBool (b : Bool) : Bool := have := trustCompiler; b` ("This ensures that `#print axioms` will track use of `reduceBool`."); same for reduceNat; `axiom ofReduceBool (a b : Bool) (h : reduceBool a = b) : a = b`.
- Lake `runForUsedConsts` scans `info.value? (allowOpaque := true)` => opaque bodies count.
- => INFERENCE (strong): any full-environment export made with v4.30.0-rc1 contains Lean.reduceBool, so `lake check --from-export` (v4.35) would report "Axiom 'Lean.trustCompiler' is not permitted; it is used by 'Lean.reduceBool'" and exit 1 even for an axiom-clean project. Matches release-note statement (#14953): trustCompiler "looked used in every environment that imported them, which made whole-environment axiom checks such as lake check less meaningful." The kernel verdicts are printed BEFORE the axiom check (checkProject: runKernels then checkUsedAxioms), so kernel acceptance is still observable.
- nanoda README (https://github.com/ammkrn/nanoda_lib): with `"unpermitted_axiom_hard_error": false` (as lake passes) "the unpermitted axiom will simply be ignored ... and will cause a hard error only if another exported declaration actually tries to use it." ; "most export files will also rely on `Lean.trustCompiler`" ; options `unsafe_permit_all_axioms`, `nat_extension`, `string_extension`. => under lake's config nanoda would fail on an old export that includes reduceBool (uses trustCompiler) (INFERENCE), and on any project using user axioms/sorry/native_decide axioms.
- Workaround (INFERENCE): run the bundled binaries directly on a v4.30-made export (con-leche replaces trustCompiler/ofReduceBool by definitions; nanoda with its own config permitting extra axioms), bypassing lake's fixed axiom whitelist.

## F28. Reference manual "Validating a Lean Proof" (latest)
Source: https://lean-lang.org/doc/reference/latest/ValidatingProofs/
- #print axioms: "If sorryAx is reported, then this theorem or one of its dependencies uses sorry or is otherwise incomplete. If axioms with _native in their names are reported, then native evaluation is used. Any other axiom means that a custom axiom was declared and used"
- lean4checker: "run lean4checker --fresh on the module"; "It trusts that the .olean files are structurally correct."
- Gold standard: "judge the proposed proof against it with lake comparator, with external checkers enabled." Remaining assumptions: "The soundness of Lean's logic. The plumbing provided by the comparator tool is correct. The sandbox used by comparator is secure. There is no implementation bug affecting all of the used checkers simultaneously. No human error or misleading presentation of the theorem statement in the trusted challenge file."
- Section title "On Lean.trustCompiler (up to Lean 4.28.0)" => native evaluation via trustCompiler/ofReduceBool is the pre-4.29 mechanism; 4.29+ uses `_native` axioms.

## F29. PR descriptions (lake check family)
- PR #14990 (merged 2026-09-07) https://github.com/leanprover/lean4/pull/14990 : "builds the current project's default targets, exports them, replays the result through the kernel, and fails on any use of non-standard axioms."
- PR #15145 (merged 2026-09-14): "--paranoid ... runs every checker bundled with release toolchains (`leanchecker-paranoid`, `lean4lean`, `nanoda` and `con-leche`) over the export in addition to Lean's own kernel, and accepts only if all of them do." (con-ron added later by #15153)
- PR #15005 (merged 2026-09-09): bwrap replaces landrun; "`COMPARATOR_LANDRUN` becomes `COMPARATOR_BWRAP`"; "`bwrap` runs either through unprivileged user namespaces or installed setuid root"; "`--unshare-all` expands to `--unshare-user-try`"; "A dependency reachable only with the user's own credentials is now out of reach" (=> private git deps need to be already present in .lake / accessible without credentials).
- PR #14884 (merged 2026-08-26): leanchecker-paranoid = leanchecker with mimalloc `MI_SECURE=3`; "The cost is roughly +26% wall-clock and +17.5% heap size."
- PR #15130 (merged 2026-09-11): bundles con-leche commit b46cb0e6.
- PR #14953 (merged 2026-08-28): removes reduceBool/reduceNat/ofReduceBool/ofReduceNat/trustCompiler "along with the kernel's support for reducing applications of the first two by running the compiler." ; "Nothing in the toolchain used them any more."

## F30. Mathlib tags + quick PhysProof exposure grep (read-only)
- `git ls-remote --tags https://github.com/leanprover-community/mathlib4`: v4.30.0-rc1, v4.30.0-rc2, v4.30.0, v4.31.0(-rc1,-rc2), v4.32.0(-rc1, -rc1-patch1), v4.32.1, v4.32.2, v4.33.0(-rc1,-rc2), v4.33.1, v4.34.0(-rc1,-rc2), v4.34.1, v4.35.0(-rc1..rc4), v4.36.0-rc1. No mathlib v4.30.x/v4.31.x patch tags.
- PhysProof worktree (2123 tracked .lean files incl. META/): in PhysProof/ library, matches for addDecl/inductDecl/opaqueDecl/skipKernelTC/ofReduceBool are COMMENTS/doc only (Interpreter.lean:383, ItFromBit.lean:346, Metatheory/VExpr.lean is a model of Lean4Lean addDecl, WilsonPlaquetteGraph.lean:431, DigitalPhysicsBootstrap.lean:225,749). => no evidence the library sends raw Declarations to the kernel (the precondition for #14484/#14576/#14616 exploitation). META/ probe files and tests/honesty-fraud-corpus/kernel_trust_fixture.lean do mention them (not library).
- Rough grep counts in PhysProof/*.lean: `native_decide` 255 occurrences in 51 files (may include comments); lines starting with `axiom` ≈ 222. => under v4.35 `lake check`: axiom gate fails (exit 1); under --paranoid, con-leche/con-ron DECLINE on first non-standard axiom (as arena `cedar` shows for `_native.native_decide.ax`). (APPROXIMATE counts.)

## F31. PhysProof lake config (read-only) + paranoid runtime estimate
- lakefile.toml: `defaultTargets = ["PhysProof"]`, one `[[lean_lib]] name = "PhysProof"`; requires quantumInfo git https://git.sr.ht/~thisness-us/Lean-QuantumInfo rev c5b75059d5 and mathlib (worktree currently shows rev "v4.35.0" — uncommitted edit by someone else; HEAD pin is v4.30.0-rc1). => `lake check` would export the PhysProof root module's full import closure.
- ESTIMATE (inference, arena hardware, full-Mathlib-sized closure): runKernels is sequential: official ~67 min + leanchecker-paranoid (+26% => ~84 min) + lean4lean ~66 min + nanoda ~10 min + con-leche ~4 min (4 jobs) + con-ron ~3 min ≈ 4 h, plus build/export. Plain `lake check` ≈ official only (~0.5–1.1 h on full Mathlib; PERF.md 28.9 min on EPYC 9455, arena 3995 s). Peak RSS ≤ ~12.4 GB (lean4lean) per kernel; export file ~6 GB for full Mathlib.

## SUMMARY STATUS: research complete 2026-10-19.
