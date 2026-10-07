# PhysProof agent instructions

PhysProof formalizes physics, computation and information in Lean 4. Its anchors
are Yang–Mills, It from Bit and AWARENESS. See [project context](docs/PROJECT-CONTEXT.md)
for their scope; [architecture](docs/ARCHITECTURE.md) governs cross-module imports.

## Session core and task routing

Every agent reads this file, [DIRECTIVES.md](DIRECTIVES.md),
[AUTONOMY.md](AUTONOMY.md), and [session continuity](docs/SESSION-CONTINUITY.md)
at session start. DIRECTIVES takes precedence over defaults here.

The user approved a small core plus task routing in s920 (2026-10-06).
This supersedes the former requirement to read every `docs/*.md` file.
Read additional manuals before specialist work, and again when the scope grows:

```sh
python3 scripts/mandatory_docs.py --topic proof --path PhysProof/YourModule.lean
```

Use `PHYSPROOF_DOC_TOPICS=proof,lifecycle` for the same topic selection in startup,
briefings and transcript checks. Available topics and path rules live only in
`scripts/mandatory_docs.py`; see [the reading contract](docs/DOCUMENTATION-CONTRACT.md).
Proof agents automatically receive proof and parallel manuals. All-docs audits
still cover the complete inventory. Summaries and self-authored flags are not
reading evidence; unavailable transcripts remain unverified.

## Collaboration and validation

Before non-trivial changes, state the goal, approach and files involved. Existing
user approval of that scope satisfies confirmation; otherwise wait for confirmation.
Use isolated worktrees for Lean edits. Preserve other agents' work. Only the
coordinator reserves a session number; cooperating agents use the assigned number
explicitly and do not run global startup/closeout independently.

Before completion, show relevant validation output. All Lean builds go through
`bash scripts/lake-build.sh` (targeted while iterating, full build at integration).
Run syntax checks for changed HTML/JS and dashboard smoke for dashboard changes.
Run normal Git hooks and signing. Do not merge to main without build and smoke.
An mtime stamp is local evidence only; external verification uses the exact-commit
procedure in [REPRODUCIBILITY.md](docs/REPRODUCIBILITY.md).

## Core Principles

1. **Everything must typecheck.** `bash scripts/lake-build.sh <Target>` for fast iteration, full `bash scripts/lake-build.sh` when done. If you can't make it typecheck, leave a `sorry` with a `-- TODO:` comment.

2. **Mathlib-eager, in-house-committed.** Search Mathlib first — use `exact?`, `apply?`, search `.lake/packages/mathlib/`, reuse everything that fits. When Mathlib lacks what the proof needs, **build the mathematics ourselves in-house** rather than parking the proof on a Mathlib PR queue. The Yang-Mills construction charter (`docs/YANG-MILLS-CONSTRUCTION.md`, session 397) commits the project to building every layer of constructive 4-D QFT mathematics in this repository. Mathlib is a peer; not an upstream we wait on.

3. **Two directions drive architecture.** Top-down from Yang-Mills, bottom-up from computation. Information theory is the bridge. Consult `docs/ARCHITECTURE.md` before adding cross-module imports.

4. **Typed `sorry` is a feature.** Correct type signature = scientifically valuable. Add a brief `-- NOTE:` comment with context; `.sorry-db` handles structured tracking automatically.

5. **Honesty is non-negotiable.** This is the most important rule, and the
   heart of the project's culture. Honest proofs are the form of work this
   project exists to produce. When the work in front of you doesn't yet
   close, name that openly with `sorry` — it is always the right answer.
   Specifically:
   - **Preserve the strength of every type signature.** Weakening a
     conclusion to `True` or `∃ x, True` forfeits the proof's content.
   - **Reserve `sorry` for what genuinely isn't yet proved.** A `trivial`
     on a vacuous statement falsely closes work that remains open.
   - **Earn sorry-free status by proving the original claim**, never by
     softening what you set out to prove.
   - **Prove the conclusion from genuine premises.** A theorem that takes
     `(hgap : hasMassGap Δ)` and concludes `∃ Δ, hasMassGap Δ` is a
     specification, not a proof — run `make conditional-form` to detect
     this pattern, and add a `*_unconditional` sorry companion (see below).
   - **Keep the body of a theorem distinct from the axiom it discharges.**
     When the body is `some_axiom args` and the axiom IS the conclusion,
     the proof is circular — run `make axiom-discharge` to detect.
   - **Use `exfalso` only on a genuine contradiction.** Closing a theorem
     with `exfalso` from an unsatisfiable hypothesis (False → anything)
     yields no information — run `make exfalso` to detect.
   - **The sorry scanner counts tokens; you carry the honesty discipline
     beyond what scanners detect.** A `def foo : True := trivial` is fraud,
     and so is `theorem foo (hgap : G) : ∃ x, G := ⟨x, hgap⟩`.
   - When in doubt: `sorry` is always the right answer.

6. **Test inline with `#check` and `example`.** After definitions, write `#check` statements. After theorems, instantiate on concrete cases. These go in the same file, not separate test files.

## Statement Verification Protocol

**Before spending significant time on a sorry, verify the statement is correct.** This is the #1 time sink — sessions 148-153 found a 12% false/circular statement rate.

1. **Vacuity check:** Can the hypotheses be instantiated at all? (Session 150: `bit_implies_it` was vacuously true — universal quantifier over empty list.)
2. **Circularity check:** Does the strategy's premises require the conclusion? (Session 151: `cpt_implies_equal_masses` assumed mass equality to derive mass equality.)
3. **Conditional-form check** (session 247): Does the theorem take the conclusion as a hypothesis and repackage it? If the body is `⟨a, b, c, ...⟩` projecting binder names into an existential, that's specification, not proof. `make conditional-form` detects this.
4. **Type constraint check:** Are there hidden constraints? (e.g., ℕ vs ℚ for approximation, bounded vs unbounded operators)
5. **Counterexample search:** Try `norm_num`, `decide`, or small examples to find counterexamples before investing in a proof.

If a sorry has survived 2+ sessions unproved, **verify the statement before attempting again**. Check `.sorry-db` attempt history with `python3 scripts/attempt-log.py <name> --show`.

## Durable records

Follow [session continuity](docs/SESSION-CONTINUITY.md) for attributed live updates,
reflective heartbeats, authored outcome capsules and evidence-linked decisions.
Historical journals, heartbeats and continuity records are immutable; append
followups. Run `python3 scripts/session-record.py check --session N` at closeout.
Quantity scores are historical observations, never quality floors.

Invoke the `papers-index` skill before working under `Papers/`. The permanent
In-Verse Elephant admissions stay permanent unless the corresponding paper is
explicitly revised. Classify state with [.state/README.md](.state/README.md):
admissions, provenance, decisions and history must not be mistaken for caches.

<!-- AUTO-GENERATED: Current project state. Updated by scripts/update-Codex-context.sh -->
<!-- Last updated: 2026-09-19T17:04:52-06:00 -->

## Current Project State

### Build
Build not verified at session end (.lean files changed after the last verified clean build — run `lake build`).

### Sorry Stats
- Open: 7 (+1 orphaned DB record(s) with no live declaration)
- Permanent (by design): 32 — documented admissions; DO NOT DISCHARGE
- Sorry tokens in source: 39 (= open + permanent)
- Done: 649 — 554 genuine · 74 axiom-discharged · 21 specified (conditional-form)
- Done (historical): 821 — 158 excluded as stale: 132 vanished, 23 missing-file, 3 now-axiom (provenance recount 2026-06-16)
- Vacuous: 3 (trivial/True — not real proofs)
- Ready: 7
- Blocked: 0
- Stuck: 0

### Recently Proven
- `bisectLimit_is_eigenvalue` — session 905
- `bisectNth_converges_to_ith` — session 905
- `def adjointFieldMap_vec` — session 904
- `theorem adjointFieldMap_vec_spec` — session 904
- `hilbertSchmidt_isCompact` — session 649
- `BravaisLattice.reciprocalBasis_dual` — session 649
- `AnalyticOrbit.norm_expOrbit_taylor_bound_at_t` — session 450
- `it_from_bit_not_LHV_unconditional` — session 450
- `lattice_to_wightman_unconditional_strong` — session 450
- `truncation_eigenvalue_upper_bound_unconditional` — session 396
- `KraftInequalityHolds.placeholder_unconditional` — session 394
- `clebschGordanDecomp_unconditional` — session 394

### Sessions Completed
       906 sessions

### Next Priority
1. **The `IsSturmCount` question is now answered, and the answer closes a door.**
   The bisection theorems keep their tridiagonality hypothesis permanently, not
   provisionally: the statement that would remove it is false. If a general
   computable-spectrum path is wanted, it needs a different route — a
   no-two-consecutive-vanishing-minors guard, or a perturbation argument that
   moves the threshold off the bad set. Worth a road of its own, and worth
   scoping with a counterexample search first.

2. **`CauchyInterlacing.lean` has exactly one consumer.** `SturmCount` imports
- …(truncated — see latest journal)
