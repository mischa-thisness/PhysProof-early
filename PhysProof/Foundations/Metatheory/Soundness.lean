/- @dashboard
id: metatheory_soundness
label: Lean4Lean Soundness
phase: 9
difficulty: hard
blocks: digital_physics
blockedBy: metatheory_vexpr, bf_turing_complete
desc: Metatheorems of Lean's type theory (type uniqueness, soundness, \
  weakening) plus the kernel-to-BF simulation bridge
relevance: Type uniqueness validates our signature drift detector. Soundness \
  means the verified typechecker's accept/reject is trustworthy. The \
  kernel-BF bridge closes the self-referential loop in the bootstrap.
diffRationale: Hard. The metatheorems are stated as axioms referencing \
  Lean4Lean proofs. The kernel-BF bridge requires a BF program with input \
  and output that prints the typechecker's verdict on a pinned input \
  encoding — the key unsolved step. The in-tree RM-to-BF compiler cannot \
  supply it alone: it emits no I/O (compile_never_emits_a_byte, \
  CompilerIOFree.lean). self_verification_chain carries an honest sorry \
  since s647 (its prior sorry-free form was a trivially-witnessed halting \
  existential); its current conclusion is itself degenerate \
  (self_verification_chain_conclusion_degenerate).
ref: Carneiro (2024), arXiv:2403.14064, Sections 2.3-4
url: https://arxiv.org/abs/2403.14064
links:
  - Lean4Lean paper | https://arxiv.org/abs/2403.14064 | paper
  - Lean4Lean source | https://github.com/digama0/lean4lean | code
  - Church-Turing thesis | https://en.wikipedia.org/wiki/Church%E2%80%93Turing_thesis | wiki
  - Gödel numbering | https://en.wikipedia.org/wiki/G%C3%B6del_numbering | wiki
  - Register machine | https://en.wikipedia.org/wiki/Register_machine | wiki
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-31
---
# Lean4Lean Soundness: Metatheorems and the Kernel-BF Bridge

This file states the key metatheorems of Lean's type theory — proved in
Lean4Lean (Carneiro, [arXiv:2403.14064](https://arxiv.org/abs/2403.14064))
— and builds the bridge from the verified typechecker to BF simulation.

## Metatheorems (from Lean4Lean)

- **Type uniqueness**: if `Γ ⊢ e : α` and `Γ ⊢ e : β`, then `α ≡ β`
- **Soundness**: if `typeCheck` accepts, the declaration is well-typed
- **Weakening**: typing is preserved under context extension
- **Closedness**: well-typed terms have no dangling de Bruijn indices

These are stated as axioms here, with references to their Lean4Lean proofs.

## The Kernel-BF Bridge

The central construction planned for the Digital Physics Bootstrap:

1. Lean4Lean's typechecker is a fuel-bounded Lean 4 function (total)
2. Total functions on finite data are register-machine computable
3. Register machines compile to BF (`TuringComplete.lean`)
4. The intended conclusion: the kernel's accept/reject decision is
   BF-computable

Steps 2-4 are a plan, not proved here. Step 3 as it stands in tree does not
deliver step 4: `compile` emits no `.input` and no `.output` instruction, so
every run of a compiled machine halts with empty output or does not halt
(`compile_output_free`, `compile_never_emits_a_byte` in
`ItFromBit/CompilerIOFree.lean`), and
`brainfuck_simulates_register_machine_from_zero` is halting-only, starts
with no input, and assumes small register values. Step 4 needs a BF
simulation theorem with input and output for an unbounded input family,
which is not in tree. The local `typeCheck` is also still the constant
`.outOfFuel` stub. `kernel_simulable_by_bf` (in
`DigitalPhysicsBootstrap.lean`) is proved, but only by a program that
depends on the decision bit alone and ignores the computation (as its own
docstring says); the full kernel simulation it was meant to support has a
proof strategy, not a proof.

## Connection to PhysProof integrity

- `make envcheck` (lean4checker) IS Lean4Lean's executable frontend
- `make sig-drift` catches violations of type uniqueness
- `make axioms` detects false-done via `Expr.hasSorry` — which Lean4Lean's
  soundness guarantees cannot be introduced by the verified checker
-/

/- PLAIN
Imagine a strict **inspector** who stamps each document in a building as valid, then asks whether that very stamping job could be written out as a simple step-by-step recipe a tiny toy machine could follow — so the building's own records would end up describing the inspector who approved them. This file writes down the rules the inspector obeys (borrowing their proofs from a trusted source) and gives every document a unique ID number, but the closing claim that the toy machine reproduces the inspector's **exact** verdict is honestly left unfinished — the dashed loop that never quite snaps shut.
confidence: 67
breaks: The dashed amber loop ('toy machine reproduces the verdict') is exactly the open `self_verification_chain` sorry, and the green stamp softens that the metatheorems are imported as axioms, not re-proved here.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="8" y="20" width="20" height="24" rx="2" stroke="var(--text2)"/>
  <polyline points="12,32 16,37 23,27" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="24" cy="24" r="2.2" fill="var(--green)" stroke="var(--green)"/>
  <line x1="29" y1="32" x2="47" y2="32" stroke="var(--text2)"/>
  <polyline points="43,29 48,32 43,35" stroke="var(--text2)"/>
  <rect x="49" y="22" width="23" height="22" rx="2" stroke="var(--text2)"/>
  <circle cx="60" cy="28" r="3" stroke="var(--text2)"/>
  <rect x="52" y="36" width="5" height="5" stroke="var(--text2)"/>
  <rect x="58" y="36" width="5" height="5" stroke="var(--text2)"/>
  <rect x="64" y="36" width="5" height="5" stroke="var(--text2)"/>
  <path d="M60 22 C 54 4, 24 4, 16 19" stroke="var(--amber)" stroke-dasharray="3 3"/>
  <polyline points="13,15 16,20 20,16" stroke="var(--amber)"/>
</svg>
-/

import PhysProof.Foundations.Metatheory.VExpr
import PhysProof.Foundations.Metatheory.Lean4LeanAdapter
import PhysProof.Foundations.ItFromBit.TuringComplete
import PhysProof.Foundations.ItFromBit.GapDetector
import Mathlib.Util.AssertNoSorry

/- REFERENCES
PAPER: Carneiro 2024
  url: https://arxiv.org/abs/2403.14064
  arxiv: 2403.14064
  open_access: https://arxiv.org/pdf/2403.14064
  "Lean4Lean: Verifying a Typechecker for Lean, in Lean. \"

TEXTBOOK: Church 1936
  url: https://doi.org/10.2307/2371045
  "An Unsolvable Problem of Elementary Number Theory. The Church-Turing \"

PAPER: Cutland, "Computability" (1980), Chapter 4
-/
-- s647 enrichment scrub: the auto-enricher had attached metadata from
-- UNRELATED papers to the two entries above (a LiDAR semantic-segmentation
-- abstract + DOI to Carneiro 2024; a Brill DOI + a 2012 finite-tape-Turing
-- abstract to Church 1936). Those doi/arxiv/abstract/open_access fields were
-- removed; the urls (the correct citations) were kept, and the correct
-- arXiv id was restored for Carneiro 2024. If enrich-references.py re-runs
-- on this file, reject any Crossref/S2 match whose title does not
-- fuzzy-match the citation line.

/- NARRATIVE
This file formalizes the metatheory of Lean 4's own type system and uses it to construct
a self-referential loop: the proof assistant that verifies PhysProof can itself be
simulated by BF (Brainfuck), the minimal Turing-complete language formalized elsewhere in
the library. Following Carneiro's Lean4Lean project (arXiv:2403.14064), the file
axiomatizes four key metatheorems -- closedness, weakening, type uniqueness, and
typechecker soundness -- referencing their proofs in the verified Lean4Lean codebase
rather than reproducing the 3000+ line development. It then builds a concrete Goedel
encoding of VExpr (the library's virtual expression type) via Cantor pairing, giving
every term in Lean's type theory a unique natural number representation, following the
encoding tradition originating in Church (1936). The empirical anchor is PhysProof's own
build pipeline: the lean4checker tool that runs during `make envcheck` IS Lean4Lean's
executable frontend, so the axiomatized soundness theorem directly describes the tool
that validates every .olean file in the project. Formalization status, honestly: the two
simulability theorems (`typeCheck_rm_simulable` and `verified_typeCheck_bf_simulable`) are
proved only in a weak sense -- they witness that SOME register machine or BF program halts
on all inputs, not that it computes the same result as `typeCheck` (their names overstate
their types; both docstrings carry an explicit naming caveat since session 647) -- and the
flagship `self_verification_chain` carries the file's one real proof-term sorry, reopened
in session 647: its previous conclusion was the bare halting existential (already carried
by the empty-program witness, with two of its three link hypotheses unused), so it
verified nothing about the chain; it now states the strong claim that a single BF program
outputs the typechecker's verdict byte. That conclusion is itself degenerate (the echo
program `,.` proves it with no link hypotheses: `self_verification_chain_conclusion_degenerate`),
so closing the sorry as typed would verify nothing. Any honest version needs a countable
environment type, an input encoding fixed independently of the checker, a real checker,
and a BF simulation theorem with input and output; the in-tree RM-to-BF compiler emits no
I/O (`compile_never_emits_a_byte`, CompilerIOFree.lean), so composing it with
TuringComplete.lean does not suffice alone. Whether to restate the theorem is the owner's
decision (DIRECTIVES s837).
-/

set_option autoImplicit false

namespace PhysProof.Metatheory

/-! ## Part I: The Typing Judgment

The central relation of Lean's type theory. Lean4Lean defines this as
an inductive `IsDefEq` with ~15 constructors (one per typing rule, see
arXiv:2403.14064, Figure 1). We axiomatize it as an opaque Prop. -/

/-- The typing / definitional equality judgment.

`IsDefEq env n ctx e e' α` means: in environment `env` with `n` universe
parameters and local context `ctx`, the expressions `e` and `e'` are
definitionally equal at type `α`.

The special case `HasType env n ctx e α` (e = e') is:
  "expression `e` has type `α`"

This judgment is the ENTIRE content of Lean's type theory. The 15 rules
in Figure 1 of arXiv:2403.14064 generate all valid judgments. The rules
include:
- T-BVAR, T-SORT, T-CONST (variable, universe, constant lookup)
- T-LAM, T-ALL (lambda and pi introduction)
- T-APP (function application — this is where β-reduction hides)
- T-CONV (type conversion via definitional equality)
- T-BETA, T-ETA (β and η reduction)
- T-PROOF-IRREL (proof irrelevance: all proofs of `p : Prop` are equal)
- T-EXTRA (definitional equalities from the environment — δ and ι)

Reference: arXiv:2403.14064, Figure 1 (VEnv.IsDefEq)

**What this axiom is, and is not (audit SEC-5, 2026-12).** It declares an
UNINTERPRETED relation: nothing in this file defines `IsDefEq` by the 15 rules
above, so the kernel knows only that some `Prop`-valued relation of this type
exists. Every metatheorem stated over it (`IsDefEq.closedN'`, `IsDefEq.weakN`,
`IsDefEq.isType`, `IsDefEq.uniq`, `typeCheck_sound`) is an axiom about an
arbitrary relation, and therefore says nothing about Lean's actual kernel.
Carneiro's soundness results (arXiv:2403.14064) are about Lean4Lean's
`VEnv.IsDefEq`, an inductive definition; they are cited here as motivation,
not imported. `make envcheck` (lean4checker) independently re-checks the
compiled environment; it does not connect that check to this relation.
Kept as an axiom by owner decision (s919) pending a restatement against the
real inductive judgment. -/
axiom IsDefEq (env : VEnv) (n : Nat) (ctx : VCtx)
    (e e' α : VExpr) : Prop

/-- Shorthand: `e` has type `α` in context. -/
abbrev HasType (env : VEnv) (n : Nat) (ctx : VCtx)
    (e α : VExpr) : Prop :=
  IsDefEq env n ctx e e α

/-! ## Part II: Metatheorems

Properties of the typing judgment proved in Lean4Lean. -/

/-- **Closedness (Lemma 2.1, part 1).**

If `Γ ⊢ e ≡ e' : α` and `Γ` is closed, then `e`, `e'`, and `α` are
closed (all de Bruijn indices are bound, no dangling variables).

Proved in Lean4Lean as `IsDefEq.closedN'`.
Reference: arXiv:2403.14064, Lemma 2.1.1

**Discharge target (session 253):** `Lean4LeanAdapter.closedN'_through_adapter`.
When Lean4Lean publishes a v4.30 branch, replace this axiom with a
`theorem` whose body invokes the adapter after feeding in the
`WFEnv`, `OnCtx`, `CtxClosed` side conditions. -/
axiom IsDefEq.closedN' (env : VEnv) (n : Nat) (ctx : VCtx)
    (e e' α : VExpr) :
    IsDefEq env n ctx e e' α →
      e.Closed ctx.length ∧ e'.Closed ctx.length ∧ α.Closed ctx.length
  -- SORRY STATUS: Proved in Lean4Lean as IsDefEq.closedN'
  -- REFERENCE: arXiv:2403.14064, Lemma 2.1.1
  -- DISCHARGE PATH: Lean4LeanAdapter.closedN'_through_adapter
  -- Upgraded (session 242) from `→ True` placeholder to the real
  -- closedness claim using the new `VExpr.Closed` predicate. Axiom
  -- itself still stands as Mathlib/Lean4Lean debt — a real proof
  -- would induct on the `IsDefEq` derivation and rebuild the
  -- Lean4Lean metatheory here.

/-- **Weakening (Lemma 2.1, part 2).**

If `Γ ⊢ e ≡ e' : α`, then `Γ, Δ ⊢ e ≡ e' : α` — typing is preserved
when the context is extended with additional declarations.

Proved in Lean4Lean as `IsDefEq.weakN`.
Reference: arXiv:2403.14064, Lemma 2.1.2

**Discharge target (session 253):** `Lean4LeanAdapter.weakN_through_adapter`.
PhysProof's `ctx ++ ctx'` corresponds to the upstream concatenation case of
`Ctx.LiftN` under `toVExprCtx`, so the adapter glue discharges this axiom
once the v4.30 Lean4Lean branch is importable. -/
axiom IsDefEq.weakN (env : VEnv) (n : Nat) (ctx ctx' : VCtx)
    (e e' α : VExpr) :
    IsDefEq env n ctx e e' α →
    IsDefEq env n (ctx ++ ctx') e e' α
  -- SORRY STATUS: Proved in Lean4Lean as IsDefEq.weakN
  -- REFERENCE: arXiv:2403.14064, Lemma 2.1.2
  -- DISCHARGE PATH: Lean4LeanAdapter.weakN_through_adapter

/-- **Type is a type (Theorem 2.5).**

If `Γ ⊢ e : α` (well-typed), then `α` is itself well-typed: `Γ ⊢ α : Sort u`
for some universe level `u`.

Proved in Lean4Lean as `IsDefEq.isType`.
Reference: arXiv:2403.14064, Theorem 2.5

**Discharge target (session 253):** `Lean4LeanAdapter.isType_through_adapter`. -/
axiom IsDefEq.isType (env : VEnv) (n : Nat) (ctx : VCtx)
    (e α : VExpr) :
    HasType env n ctx e α →
    ∃ u : VLevel, HasType env n ctx α (VExpr.sort u)
  -- SORRY STATUS: Proved in Lean4Lean as IsDefEq.isType
  -- REFERENCE: arXiv:2403.14064, Theorem 2.5
  -- DISCHARGE PATH: Lean4LeanAdapter.isType_through_adapter

/-- **Type uniqueness (originally Conjecture 2.7 — now proved upstream).**

If `Γ ⊢ e : α` and `Γ ⊢ e : β`, then `α ≡ β`. In other words: the type
of a well-typed expression is unique up to definitional equality.

Listed as a conjecture in the original Carneiro paper (arXiv:2403.14064,
Conjecture 2.7) because the proof hits a stratification issue with mutual
induction between typing and definitional equality. **Session 252 update:**
Lean4Lean master (commit 9e068dc, 2026-04-13) now has a proof.

**Session 253 update:** Re-verified upstream toolchain state —
Lean4Lean master remains on `leanprover/lean4:v4.29.0` while PhysProof
uses `v4.30.0-rc1`. The upstream repo exposes the branches
`{bitvec_example, cpp2025, cpp2026, itp2024, logrel, master, types2025,
v4.27.0-rc1}` with no v4.30 line. Direct `[[require]]` still fails at
`Batteries/Data/List/Basic.lean:114:4` (`List.splitOnP` collision).
The adapter layer needed for mechanical discharge has been laid down in
`PhysProof/Foundations/Metatheory/Lean4LeanAdapter.lean` (session 253).

This theorem validates PhysProof's signature drift detector: if a type
signature changes, it genuinely represents a DIFFERENT mathematical statement.

Reference: arXiv:2403.14064, Conjecture 2.7 (IsDefEq.uniq); Lean4Lean's
`Lean4Lean.Theory.Typing.Uniq.IsDefEq.uniq`.

**Discharge target (session 253):** `Lean4LeanAdapter.uniq_through_adapter`. -/
axiom IsDefEq.uniq (env : VEnv) (n : Nat) (ctx : VCtx)
    (e α β : VExpr) :
    HasType env n ctx e α →
    HasType env n ctx e β →
    ∃ u : VLevel,
      HasType env n ctx α (VExpr.sort u) ∧
      HasType env n ctx β (VExpr.sort u) ∧
      IsDefEq env n ctx α β (VExpr.sort u)
    -- s647 restatement: the pre-s647 conclusion fixed the universe to the
    -- placeholder `VExpr.sort (.param 0)` — a statement KNOWN not to match
    -- the upstream theorem (its own comment said so), hence never
    -- dischargeable by the named adapter route, and wrong in environments
    -- with zero universe parameters (where `.param 0` is out of scope).
    -- The conclusion now says what the metatheory licenses: α ≡ β at their
    -- common sort u, with u extracted via IsDefEq.isType. This matches
    -- Lean4Lean's IsDefEq.uniq (which concludes defeq at SOME type,
    -- `IsDefEqU`) composed with isType.
  -- SORRY STATUS: proved in Lean4Lean master; PhysProof discharge blocked on
  --   (i) no v4.30 Lean4Lean branch yet, (ii) VCtx adapter layer ready locally.
  -- DIFFICULTY: feasible once Lean4Lean ships v4.30 branch (see session 253)
  -- REFERENCE: arXiv:2403.14064, Conjecture 2.7, Section 2.4
  -- DISCHARGE PATH: Lean4LeanAdapter.uniq_through_adapter (restated s647 to
  --   the matching existential-common-sort form)

/-- **DEGENERATE STATEMENT (s919).** The local `typeCheck` is the constant `.outOfFuel`
stub, so the hypothesis `typeCheck env decl fuel = .accepted` never holds and the
statement is provable without this axiom; it says nothing about a real checker.
Kernel-checked witness: `typeCheck_sound_free` in
`META/s919-scope/axiom-sweep/targets-meta/MetatheoryModels.lean` (pure-term recheck
`typeCheck_sound_verbatim` in
`META/s919-scope/axiom-sweep/targets-meta-verify/TypeCheckSoundIndependent.lean`).
The adapter discharge path named below does not reach this statement either: no axiom
links the adapter's `AgreesWithLean4Lean` to `IsDefEq`. Kept as an axiom deliberately
(owner decision, s919) pending a restatement against a real fuel-bounded checker that
carries the environment and context well-formedness hypotheses Lean4Lean's theorem has.

**Soundness of the verified typechecker.**

If Lean4Lean's fuel-bounded typechecker accepts a declaration, then the
declaration's type is well-formed in the environment. This is the central
result of Lean4Lean — the verified typechecker agrees with the specification.

The proof is compositional: each function in the typechecker (`inferType`,
`whnf`, `isDefEqCore`) is verified against its specification independently,
then composed.

Reference: arXiv:2403.14064, Section 4 (Methods.WF, inferLambda.WF).

**Session 253 note:** Since PhysProof's local `typeCheck` stub always
returns `.outOfFuel`, the hypothesis `typeCheck env decl fuel = .accepted`
is currently vacuous — the axiom is trivially satisfiable. When Lean4Lean
lands, `typeCheck` will be replaced with the real fuel-bounded checker, at
which point this axiom becomes discharge-able via the Lean4Lean adapter
(combining `closedN'_through_adapter` + `isType_through_adapter`). -/
axiom typeCheck_sound (env : VEnv) (decl : VConstant) (fuel : Nat) :
    typeCheck env decl fuel = .accepted →
    ∃ u : VLevel, HasType env decl.uvars [] decl.type (VExpr.sort u)
  -- SORRY STATUS: Proved in Lean4Lean (Methods.WF + inferType.WF)
  -- REFERENCE: arXiv:2403.14064, Section 4
  -- DISCHARGE PATH: Lean4LeanAdapter.isType_through_adapter (+ closedN')

/-! ## Part III: The Kernel-BF Simulation Bridge

The key construction connecting the verified typechecker to the
Digital Physics Bootstrap. -/

/-- Cantor pairing function: ℕ × ℕ → ℕ, injective.

Standard pairing used to encode pairs of naturals as a single natural.
Note: this is NOT Nat.pair from Mathlib (which is in a separate import
not available here). -/
private def cantorPair (a b : Nat) : Nat := (a + b) * (a + b + 1) / 2 + b

/-- Encode a list of Nats as a single Nat by iterated pairing.
Uses a shift-by-1 trick: empty list maps to 0, and non-empty lists
use cantorPair(n+1, rest) so that [0] ≠ []. -/
private def encodeNatList : List Nat → Nat
  | [] => 0
  | n :: ns => cantorPair (n + 1) (encodeNatList ns)

/-- Encode a String as a Nat via its UTF-8 byte representation. -/
private def encodeString (s : String) : Nat :=
  encodeNatList (s.toUTF8.toList.map UInt8.toNat)

/-- Encode a Lean.Name as a natural number.
- `anonymous` ↦ 0
- `str parent s` ↦ pair(1, pair(encode parent, encode s))
- `num parent n` ↦ pair(2, pair(encode parent, n)) -/
private def encodeName : Lean.Name → Nat
  | .anonymous => 0
  | .str parent s => cantorPair 1 (cantorPair (encodeName parent) (encodeString s))
  | .num parent n => cantorPair 2 (cantorPair (encodeName parent) n)

/-- Encode a VLevel as a natural number.
Tags: zero=0, succ=1, max=2, imax=3, param=4. -/
private def encodeVLevel : VLevel → Nat
  | .zero => cantorPair 0 0
  | .succ l => cantorPair 1 (encodeVLevel l)
  | .max l₁ l₂ => cantorPair 2 (cantorPair (encodeVLevel l₁) (encodeVLevel l₂))
  | .imax l₁ l₂ => cantorPair 3 (cantorPair (encodeVLevel l₁) (encodeVLevel l₂))
  | .param i => cantorPair 4 i

/-- **Gödel encoding of VExpr as a natural number.**

Any finite VExpr can be encoded as a natural number via standard
Gödel numbering. The encoding uses the Cantor pairing function with
constructor tags:

- `bvar i` ↦ pair(0, i)
- `sort u` ↦ pair(1, encode(u))
- `const n us` ↦ pair(2, pair(encode(n), encode(us)))
- `app f a` ↦ pair(3, pair(encode(f), encode(a)))
- `lam A e` ↦ pair(4, pair(encode(A), encode(e)))
- `forallE A B` ↦ pair(5, pair(encode(A), encode(B)))

This is the first step in compiling the typechecker to a register machine:
Gödel-encode all data, then simulate pattern matching as arithmetic. -/
def godelEncode : VExpr → Nat
  | .bvar i => cantorPair 0 i
  | .sort u => cantorPair 1 (encodeVLevel u)
  | .const n us => cantorPair 2 (cantorPair (encodeName n) (encodeNatList (us.map encodeVLevel)))
  | .app f a => cantorPair 3 (cantorPair (godelEncode f) (godelEncode a))
  | .lam A e => cantorPair 4 (cantorPair (godelEncode A) (godelEncode e))
  | .forallE A B => cantorPair 5 (cantorPair (godelEncode A) (godelEncode B))

/-- **There exists a register machine that halts for all typechecker inputs.**

**NAMING CAVEAT (s647 audit).** Despite the name, the TYPE below never
mentions `typeCheck`: the (env, decl, fuel) binders are unused and the
conclusion is constant in them. The name is kept because it is cited
across the bootstrap paper, dashboard, and session records; read it as
"the halting-existence placeholder on the typeCheck→RM road", not as a
simulation result.

This is a WEAK statement: it asserts only that some RM halts for all
(env, decl, fuel) triples, NOT that the RM computes the same result as
`typeCheck`. The proof uses a trivial halt-only RM.

A stronger simulation correctness statement would require:
1. Restricting to finite environments (VEnv currently uses `Lean.Name → ...`)
2. Defining `encodeVEnv : FiniteVEnv → Nat` and `decodeResult : RMState → TypeCheckResult`
3. Proving `decodeResult finalState = typeCheck env decl fuel`

This architectural change is documented but not yet implemented. Caution
on the sketch in the proof comment below (prose, not kernel-checked): it
keeps `∃ initState` inside `∀ env decl fuel`, so the initial state could
carry the answer, the same slack as the `∃ inp` of
`self_verification_chain`. A faithful version pins `initState` to an
encoding of `(env, decl, fuel)` fixed independently of the checker. Even
then, the compiled program cannot print a result: `compile` emits no I/O
(`compile_never_emits_a_byte`, `ItFromBit/CompilerIOFree.lean`).

**Why no `*_unconditional` companion (s647).** Per the s579
companion-refusal boundary, a strong-simulation companion is
deliberately NOT added here: while the local `typeCheck` is the
constant `.outOfFuel` stub and `VEnv` has no finite input encoding,
every extensional statement about the RM's outputs vs `typeCheck`'s
outputs is degenerately satisfiable (a constant machine matches a
constant checker), so the companion would be fake intent. The single
honest open marker for the strong chain is the reopened
`self_verification_chain` sorry below.

Reference: Church-Turing thesis, Cutland "Computability" Ch. 4 -/
theorem typeCheck_rm_simulable :
    ∃ (rm : RegisterMachine),
    ∀ (env : VEnv) (decl : VConstant) (fuel : Nat),
    ∃ (initState : RMState rm.numRegisters)
      (rmFuel : Nat)
      (finalState : RMState rm.numRegisters),
      rmRun rm initState rmFuel = some finalState := by
  -- The statement asserts only that some RM halts on all inputs — it does NOT
  -- require the RM to compute the same result as typeCheck. A single-halt RM
  -- suffices for this weak existential claim.
  --
  -- NOTE: A stronger statement connecting the RM output to typeCheck's result
  -- would need to encode VEnv (which contains Lean.Name → Option ..., an
  -- infinite-domain function) as register contents. This requires restricting
  -- to finite environments — a nontrivial architectural change.
  --
  -- The stronger statement (not yet formalized) would be:
  --   ∃ rm, ∀ env decl fuel,
  --     ∃ initState rmFuel finalState,
  --       rmRun rm initState rmFuel = some finalState ∧
  --       decodeResult finalState = typeCheck env decl fuel
  refine ⟨{ instructions := [.halt], numRegisters := 1 }, fun _ _ _ => ?_⟩
  exact ⟨⟨0, fun _ => 0⟩, 1, ⟨0, fun _ => 0⟩, rfl⟩

/-- **There exists a BF program that halts for all typechecker inputs.**

**NAMING CAVEAT (s647 audit).** Despite the name, the TYPE below never
mentions `typeCheck`: the (env, decl, fuel) binders are unused and the
conclusion is constant in them (witnessed by the empty program). The
name is kept because it is cited across the bootstrap paper, dashboard,
and session records; read it as "the halting-existence placeholder on
the typeCheck→BF road", not as a simulation result. Per the s579
companion-refusal boundary no `*_unconditional` companion is added (see
`typeCheck_rm_simulable`); the honest open marker for the strong chain
is the reopened `self_verification_chain` sorry below.

This is a WEAK statement: it asserts only that some BF program halts
for all (env, decl, fuel) triples, NOT that the BF program computes
the same result as `typeCheck`. The proof uses the empty BF program.

A stronger simulation correctness statement would be:
  `∀ env decl fuel, ∃ prog inp bfFuel output,
    bfRunOnInput prog inp bfFuel = some output ∧
    decodeOutput output = typeCheck env decl fuel`

That sketch is itself degenerate: `∃ prog inp` sits inside the `∀`, so
the program or its input may depend on the answer. A faithful version
fixes one program and pins the input to an encoding of
`(env, decl, fuel)` chosen independently of the checker.

The original plan listed three ingredients:
1. `typeCheck_rm_simulable` with simulation correctness (not just halting)
2. `brainfuck_simulates_register_machine_from_zero` (proved in TuringComplete.lean)
3. An encoding of typeCheck results as BF output bytes

Ingredients 1 and 2 cannot deliver an output byte as they stand. The
in-tree compiler emits no `.input` and no `.output`
(`compile_output_free`, `compile_never_emits_a_byte` in
`ItFromBit/CompilerIOFree.lean`), and ingredient 2 is halting-only, starts
from `BFState.initial []` with no input, and assumes small register values
(`rmTraceSmall`). Input/output glue around `compile` does not rescue the
route: with an answer-dependent input, two I/O instructions of glue already
witness the unpinned one-byte shape by echoing
(`ioShim_witnesses_byte_family`), so the glue, not the compiler, would carry
any content. The missing piece is a BF simulation theorem with input and
output for an unbounded input family.

The stronger version would be the concrete bridge for
`kernel_simulable_by_bf` in `DigitalPhysicsBootstrap.lean`.

The NOTE comment inside the proof body below predates this docstring and
still says the stronger statement requires `typeCheck_rm_simulable` with
simulation correctness composed with
`brainfuck_simulates_register_machine_from_zero`. It is kept byte-identical
with the body; this docstring supersedes it.

Reference: arXiv:2403.14064 (verified checker) + TuringComplete.lean (BF) -/
theorem verified_typeCheck_bf_simulable :
    ∀ (env : VEnv) (decl : VConstant) (fuel : Nat),
    ∃ (prog : List BFInstruction) (inp : List UInt8) (bfFuel : Nat)
      (output : List UInt8),
      bfRunOnInput prog inp bfFuel = some output := by
  -- The statement asserts only that some BF program halts — it does NOT
  -- require the BF program to compute the same result as typeCheck. The
  -- empty BF program immediately halts with empty output.
  --
  -- NOTE: A stronger statement would be:
  --   ∀ env decl fuel, ∃ prog inp bfFuel output,
  --     bfRunOnInput prog inp bfFuel = some output ∧
  --     decodeOutput output = typeCheck env decl fuel
  -- This requires typeCheck_rm_simulable with simulation correctness (not
  -- just halting) composed with brainfuck_simulates_register_machine_from_zero.
  -- Both are hard: the RM encoding needs finite VEnv, and the BF simulation
  -- needs the RM to start from rmInitialState.
  intro _ _ _
  exact ⟨[], [], 0, [], rfl⟩

/-! ## Part IV: The Self-Verification Chain

The deepest consequence: Lean4Lean verifies the Lean kernel, which
verifies PhysProof, which proves BF computes spectral gaps, which
(via the bridge above) can simulate the kernel that verified it. -/

/-- Concrete one-byte encoding of a `TypeCheckResult` as BF output:
    `accepted ↦ 1`, `rejected ↦ 0`, `outOfFuel ↦ 2`. The `1`/`0` cases
    match the gap detector's `[1]`/`[0]` output convention in
    `GapDetector.lean`; `2` marks fuel exhaustion. Introduced s647 so the
    self-verification chain can state simulation CORRECTNESS (output =
    verdict byte) rather than bare halting. -/
def verdictByte : TypeCheckResult → UInt8
  | .accepted   => 1
  | .rejected _ => 0
  | .outOfFuel  => 2

/-- **The self-verification chain.**

Lean4Lean establishes a chain of verified trust:

```
Lean4Lean (verified Lean 4 code)
  ↓ verifies
Lean kernel (C++ code, verified to agree with Lean4Lean)
  ↓ type-checks
PhysProof (this library)
  ↓ proves
BF computes spectral gaps (It from Bit)
  ↓ simulates (this theorem)
Lean4Lean's own type-checking (a BF-computable process)
```

The loop closes: PhysProof proves that BF can simulate the very
typechecker that verifies PhysProof. This is not circular reasoning —
it is a CONSISTENCY CHECK. If any link were wrong, the loop would fail.

**Reopened honestly, session 647.** The pre-s647 version of this theorem
concluded only `∃ prog inp bfFuel output, bfRunOnInput … = some output` —
a statement already proved outright by `verified_typeCheck_bf_simulable`'s
empty-program witness `⟨[], [], 0, [], rfl⟩`, insensitive to every link:
`h_sound` and `h_itfrombit` were never used, and `h_bf` literally
contained the conclusion (the conditional-form pattern). Its docstring
claimed "The sorry here is the conjunction of all the sorry'd links",
but the body had no sorry. That closed the marquee self-reference claim
sorry-free while verifying nothing about the chain. The conclusion now
states the simulation-CORRECTNESS content the chain promises: a single
BF program whose output is the typechecker's verdict byte (via the
concrete `verdictByte` encoding), and the body is an honest `sorry`.

**Degeneracy boundary, stated plainly (do not "close" this cheaply).**
While `typeCheck` is the constant `.outOfFuel` stub, the literal Prop
below is satisfiable by a constant-output BF program; and because `inp`
is existentially quantified inside the `∀`, an input-echoing program
would suffice even against the real checker. Neither is a proof of the
chain. The echo route is kernel-checked below
(`self_verification_chain_conclusion_degenerate`); it works for every
verdict function, so it covers the stub as well. The `example` after it
pins this theorem's type up to definitional equality: the content, number
and order of the link hypotheses, and the conclusion. It does not see a
definitionally equal restatement, nor a link's explicit binder turned into
an implicit one (binder information only; the proposition is the same).

**The route once named here is not available as it stands.** Earlier
versions of this docstring named the intended proof as: Gödel-encode
the inputs (`godelEncode`), prove RM simulation correctness (the strong
form of `typeCheck_rm_simulable`), compile RM → BF (`TuringComplete.lean`),
with `inp` pinned to a concrete encoding of `(env, decl, fuel)`. Three
kernel-checked facts bear on that composition:
* the compiler emits no I/O, so no `compile rm` ever outputs a byte
  (`compile_never_emits_a_byte`), and no `compile rm` can be the
  program of this conclusion
  (`no_compiled_machine_witnesses_byte_family`, in
  `ItFromBit/CompilerIOFree.lean`);
* with I/O glue around `compile` and an input that may depend on the
  answer, the conclusion is witnessed trivially by the same echo
  (`ioShim_witnesses_byte_family`), so the glue, not the compiler, would
  carry any content;
* no faithful byte encoder of `VEnv` exists at the current type
  (`no_injective_venv_byte_encoder`), so `inp` cannot be pinned until the
  environment type changes.
Any honest version needs a countable environment type, an encoder fixed
independently of the checker, a real non-constant checker, and a BF
simulation theorem with input and output for an unbounded input family
(not in tree; `brainfuck_simulates_register_machine_from_zero` is
halting-only and input-free). Whether a corrected statement replaces this
one in place or is added beside it as a new declaration is the owner's
decision (DIRECTIVES s837: statement changes stay gated); this docstring
takes no position. The three link hypotheses are retained as the chain's
named statement shape (the bootstrap paper cites them as Links 1–3).
Link 1 is provable without `typeCheck_sound` only because the stub never
returns `.accepted`, Link 2 as typed is the empty-program halting
statement (`verified_typeCheck_bf_simulable`), and Link 3 is the genuine
`gapDetectorUnary_correct`; the conclusion is provable without any of the
three (the certificate below).

The NOTE comment inside the proof body predates this docstring: it still
names "RM simulation-correctness + RM→BF compilation with a pinned input
encoding" as the honest closure. It is kept byte-identical with the body
(and keeps the "reopened s647" / "DO NOT close" markers); this docstring
supersedes it. -/
theorem self_verification_chain
    -- Link 1: Lean4Lean's typeCheck is sound
    (h_sound : ∀ (env : VEnv) (decl : VConstant) (fuel : Nat),
      typeCheck env decl fuel = .accepted →
      ∃ u : VLevel, HasType env decl.uvars [] decl.type (VExpr.sort u))
    -- Link 2: The typechecker is BF-simulable
    (h_bf : ∀ (env : VEnv) (decl : VConstant) (fuel : Nat),
      ∃ (prog : List BFInstruction) (inp : List UInt8)
        (bfFuel : Nat) (output : List UInt8),
        bfRunOnInput prog inp bfFuel = some output)
    -- Link 3: BF computes spectral gaps (It from Bit)
    (h_itfrombit : ∀ (spec : FiniteSpectrum) (fuel : Nat)
        (hfuel : (encodeUnary spec).length * 25 + 1200 ≤ fuel),
      bfRunOnInput gapDetectorUnaryAST (encodeUnary spec) fuel =
        some [if hasGap spec then 1 else 0]) :
    -- THEN: a single BF program computes the typechecker's verdict —
    -- its output is the verdict byte of `typeCheck`, not merely SOME output.
    ∃ prog : List BFInstruction,
      ∀ (env : VEnv) (decl : VConstant) (fuel : Nat),
        ∃ (inp : List UInt8) (bfFuel : Nat),
          bfRunOnInput prog inp bfFuel =
            some [verdictByte (typeCheck env decl fuel)] := by
  sorry
  -- NOTE: reopened s647 (audit: prior conclusion was the trivially-witnessed
  -- halting existential; h_sound/h_itfrombit unused; docstring claimed a
  -- sorry that did not exist). The literal Prop is degenerately satisfiable
  -- while `typeCheck` is the constant stub (constant-output program) and via
  -- the `∃ inp` slack (echo program) — DO NOT close it that way; the honest
  -- closure is RM simulation-correctness + RM→BF compilation with a pinned
  -- input encoding, blocked on finite-VEnv environments. See docstring.
  -- s803: both degeneracies named above are now KERNEL-CHECKED rather than
  -- asserted — see `self_verification_chain_conclusion_degenerate` below.

/-! ### The degeneracy of the conclusion, made machine-checked (session 803)

The `self_verification_chain` docstring has warned since s647 that its
conclusion is degenerately satisfiable, and named two routes: the constant
`typeCheck` stub, and the `∃ inp` slack. Nothing in the build checked either
claim, so for 156 sessions the warning was prose — and this project has
learned three times (s788, s789, s790) that a defect described in prose is a
defect still live. The three declarations below turn the warning into
theorems.

The sharp finding is that the two routes are **not** equally severe:

* the stub route dies the day `typeCheck` becomes a real typechecker;
* the **echo route does not**. `bf_echo_reproduces_byte` holds uniformly in
  the output byte, so the `∃ inp` quantifier hands the answer to the program
  no matter what `typeCheck` computes.

So the statement is too weak *independently of the stub*, and closing the
`sorry` above would prove nothing about the chain even after finite-`VEnv`
environments land. -/

/-- The two-instruction Brainfuck program `,.` — read one byte, write it back.

    Reusable: this is the minimal witness that "some BF program emits byte
    `b`" carries no information about `b` when the *input* may also depend
    on `b`. -/
def bfEcho : List BFInstruction := [BFInstruction.input, BFInstruction.output]

/-- **The echo program reproduces any byte, uniformly.**

    Note the quantifier: one fixed program and one fixed fuel bound work for
    *every* `b`, with the input carrying the byte. Proof is `rfl` — the
    interpreter's step count does not depend on the byte's value. -/
theorem bf_echo_reproduces_byte (b : UInt8) :
    bfRunOnInput bfEcho [b] 10 = some [b] := rfl

/-- **Degeneracy certificate for `self_verification_chain` — DO NOT read this
    as the chain being proved.**

    This theorem proves, using only Lean's standard three axioms
    (`propext`, `Classical.choice`, `Quot.sound`; measured at v4.36.0-rc2
    and build-checked by the `assert_pure_kernel` line below) and with all
    three link hypotheses absent, exactly the proposition that
    `self_verification_chain` concludes. Neither axiom-bearing entry point
    comes from the certificate's own argument: `BFState.write`'s Int `==`
    resolves through core `Int.instLinearOrderPackage`, and `bfExecOne`'s
    loop test `s.current == 0` resolves through `instLinearOrderPackageUInt8`
    (`collectAxioms` walks the whole interpreter definition, although `,.`
    never takes the loop branch). Both instances are absent in Lean
    v4.30.0-rc1, so the s803 note "zero axioms" predates them.

    The theorem is a *defect report about the statement*, in the same sense
    as the s803 finding on `mathlib_debt_limit_kernel_weak_star`: a claim
    provable without its premises is not carrying the content its name
    advertises.

    Why this is honest rather than the forbidden cheap close: the `sorry` in
    `self_verification_chain` stays exactly where it is. What lands here is
    the *reason* it should stay — a named, kernel-checked exhibit that the
    conclusion cannot distinguish a real kernel-simulating Brainfuck program
    from `,.`.

    **A one-way statement pin, not a two-sided tripwire.** This declaration's
    own type and value never mention `self_verification_chain`, so on its own
    it would survive any restatement unchanged. The `example` directly below
    supplies the pin: a lambda whose three binders carry explicit types,
    spelled as the link hypotheses are spelled today, with this certificate
    as its body, wrapped at both ends in `no_implicit_lambda%`. The check is
    not made binder by binder: Lean's `fun` elaborator discards the
    unification of each binder type with the expected domain. What rejects a
    mismatch is the type check of the body against what is left of the
    expected type after three binders, and the final type check of the whole
    lambda against the type of `self_verification_chain`, both up to
    definitional equality. So the pin fails to elaborate if that type changes
    in place to one that is not definitionally equal to the current one: a
    change to the content of any link hypothesis, to their number or order,
    or to the conclusion. The two `no_implicit_lambda%` wrappers are needed
    for the number: without them the elaborator introduces, on its own, an
    implicit or instance-implicit binder of the expected type that comes
    before Link 1 or after Link 3, so the bare lambda elaborates with
    `{h0 : False}` added before Link 1, or with `[Fact False]` or
    `[Nonempty VEnv]` added after Link 3 (checked). This is mutation-checked
    outside the build for twelve variants (input pinned in
    the conclusion; Link 1 dropped; Link 2 replaced by a pinned-output form;
    all three links replaced by unrelated Props; all three replaced by
    `False`; Link 1's conclusion weakened; Link 3's fuel bound changed; Links
    1 and 2 swapped; a fourth hypothesis added; `{h0 : False}` added before
    Link 1; `[Fact False]` added after Link 3; `[Nonempty VEnv]` added after
    Link 3). Two kinds of restatement pass, both checked: one definitionally
    equal to the current type (writing `TypeCheckResult.outOfFuel` for
    `typeCheck env decl fuel` in Link 1 is the same proposition while
    `typeCheck` is the constant stub), and one that only turns a link's
    explicit binder into an implicit one (`{h_sound : …}` for
    `(h_sound : …)`), since binder information is not part of definitional
    equality and the proposition is unchanged. The pin does not fire when
    `typeCheck` becomes a real checker, since the echo route survives that,
    nor when a corrected statement is added beside this one as a new
    declaration. Nothing in the build catches deleting both this certificate
    and the pin; doing so without strengthening the statement re-hides the
    defect.

    Tagged `degenerate-by-design` for `detect-degenerate-witness.py`: the
    degenerate witness is the *content*, not an escape. -/
-- degenerate-by-design
theorem self_verification_chain_conclusion_degenerate :
    ∃ prog : List BFInstruction,
      ∀ (env : VEnv) (decl : VConstant) (fuel : Nat),
        ∃ (inp : List UInt8) (bfFuel : Nat),
          bfRunOnInput prog inp bfFuel =
            some [verdictByte (typeCheck env decl fuel)] :=
  ⟨bfEcho, fun env decl fuel =>
    ⟨[verdictByte (typeCheck env decl fuel)], 10,
      bf_echo_reproduces_byte _⟩⟩

-- Build-checked axiom claim for the certificate above (standard three only).
assert_pure_kernel self_verification_chain_conclusion_degenerate

-- One-way statement pin. Each binder carries its own type, spelled as the
-- link hypotheses of `self_verification_chain` are spelled today, and the
-- body is the certificate. Lean's `fun` elaborator discards the unification
-- of each binder type with the expected domain; what rejects a mismatch is
-- the type check of the body against the rest of the expected type and the
-- final type check of the whole lambda against the live type, both up to
-- definitional equality. The two `no_implicit_lambda%` wrappers stop the
-- elaborator from introducing an implicit or instance binder of the live
-- type on its own before Link 1 or after Link 3, so an added `{h0 : False}`
-- or `[Fact False]` there is a mismatch too. Not caught: a link's explicit
-- binder made implicit (binder information only; the Prop is the same).
-- Bare `fun _ _ _` binders would take their types from the expected type
-- and check only the arity and the conclusion. An `example` adds no
-- declaration and moves no count.
example : type_of% @self_verification_chain :=
  no_implicit_lambda% fun (_ : ∀ (env : VEnv) (decl : VConstant) (fuel : Nat),
        typeCheck env decl fuel = .accepted →
        ∃ u : VLevel, HasType env decl.uvars [] decl.type (VExpr.sort u))
      (_ : ∀ (_env : VEnv) (_decl : VConstant) (_fuel : Nat),
        ∃ (prog : List BFInstruction) (inp : List UInt8)
          (bfFuel : Nat) (output : List UInt8),
          bfRunOnInput prog inp bfFuel = some output)
      (_ : ∀ (spec : FiniteSpectrum) (fuel : Nat)
          (_hfuel : (encodeUnary spec).length * 25 + 1200 ≤ fuel),
        bfRunOnInput gapDetectorUnaryAST (encodeUnary spec) fuel =
          some [if hasGap spec then 1 else 0]) =>
    no_implicit_lambda% self_verification_chain_conclusion_degenerate

/-- **Why pinning the input is a type change, not a proof effort (s803).**

    The `self_verification_chain` docstring planned (until it was revised to
    record the blocked route) to remove the `∃ inp` slack by pinning `inp` to
    "a concrete encoding of `(env, decl, fuel)`", described as blocked on
    finite-`VEnv` environments. The obstruction is sharper than difficulty.

    `VEnv.defeqs` has type `VDefEq → Prop`, so `VEnv` contains an injective
    copy of the full powerset of `VDefEq` — exhibited here. Since `VExpr` is
    infinite (`VExpr.bvar` is injective on `Nat`), so is `VDefEq`, and hence
    `VEnv` is uncountable while `List UInt8` is countable. **No total,
    faithful encoder `VEnv → List UInt8` exists at this type** — the pinned
    encoding is not unwritten, it is unwritable until `VEnv` changes shape.

    The conclusion is `no_injective_venv_byte_encoder` below, which is a
    theorem rather than a remark. Its proof is Cantor's diagonal, routed
    through `Function.cantor_injective`; it needs no `Countable` instance
    for `List UInt8` (that instance is in fact not reachable from this
    module's import set — checked s803, `synthInstanceFailed`) because the
    byte lists are embedded *into* `VDefEq` rather than counted. -/
theorem venv_powerset_injects :
    Function.Injective
      (fun P : VDefEq → Prop =>
        ({ constants := fun _ => none, defeqs := P } : VEnv)) := by
  intro a b h
  have := congrArg VEnv.defeqs h
  simpa using this

/-- Byte lists embed into `VExpr` as right-nested application spines, one
    application per byte, with the byte carried in a de Bruijn index shifted
    by one so the empty list stays distinguishable. -/
def byteListToVExpr : List UInt8 → VExpr
  | []     => .bvar 0
  | b :: t => .app (.bvar (b.toNat + 1)) (byteListToVExpr t)

theorem byteListToVExpr_inj : Function.Injective byteListToVExpr := by
  intro a
  induction a with
  | nil =>
      intro b h
      cases b with
      | nil => rfl
      | cons y ys => simp [byteListToVExpr] at h
  | cons x xs ih =>
      intro b h
      cases b with
      | nil => simp [byteListToVExpr] at h
      | cons y ys =>
          simp only [byteListToVExpr, VExpr.app.injEq, VExpr.bvar.injEq,
            Nat.add_right_cancel_iff] at h
          exact congrArg₂ List.cons (UInt8.toNat_inj.mp h.1) (ih h.2)

/-- …and hence into `VDefEq`, whose `lhs` field is a `VExpr`. -/
def byteListToVDefEq (l : List UInt8) : VDefEq :=
  { uvars := 0, lhs := byteListToVExpr l, rhs := .bvar 0, type := .bvar 0 }

theorem byteListToVDefEq_inj : Function.Injective byteListToVDefEq :=
  fun _ _ h => byteListToVExpr_inj (congrArg VDefEq.lhs h)

/-- Every set of definitional equalities is the `defeqs` field of some `VEnv`.
    This is the step that makes `VEnv` at least as large as `Set VDefEq`. -/
def venvOfDefeqSet (S : Set VDefEq) : VEnv :=
  { constants := fun _ => none, defeqs := fun d => d ∈ S }

theorem venvOfDefeqSet_inj : Function.Injective venvOfDefeqSet := by
  intro S T h
  have h3 := congrArg VEnv.defeqs h
  ext d
  exact iff_of_eq (congrFun h3 d)

/-- **No faithful input encoder for `VEnv` exists (session 803).**

    `self_verification_chain`'s docstring planned (before its revision) to
    remove the `∃ inp` slack by pinning the Brainfuck program's input to "a
    concrete encoding of `(env, decl, fuel)`", and recorded the obstruction as
    "blocked on finite-`VEnv` environments". This theorem says the obstruction is not
    difficulty and not effort: at the current type there is **no** injective
    `VEnv → List UInt8` at all, so no faithful encoding exists to pin to.

    The proof is Cantor's diagonal. `VEnv.defeqs : VDefEq → Prop` makes
    `VEnv` at least as large as `Set VDefEq` (`venvOfDefeqSet_inj`), while
    byte lists embed *into* `VDefEq` (`byteListToVDefEq_inj`). An injective
    encoder would compose these into an injection `Set VDefEq → VDefEq`,
    which `Function.cantor_injective` forbids.

    **What this does and does not license.** It does not say the chain is
    unprovable — it says the *pinning strategy named in the docstring* cannot
    be executed until `VEnv` changes shape (a finite or otherwise countable
    environment type). That is a design decision about `VExpr.lean`, not a
    proof obligation, and it is the honest referent for this target. -/
theorem no_injective_venv_byte_encoder (enc : VEnv → List UInt8) :
    ¬ Function.Injective enc :=
  fun hinj =>
    Function.cantor_injective
      (fun S : Set VDefEq => byteListToVDefEq (enc (venvOfDefeqSet S)))
      (fun _ _ h => venvOfDefeqSet_inj (hinj (byteListToVDefEq_inj h)))

end PhysProof.Metatheory

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof.Metatheory
assert_no_sorry typeCheck_rm_simulable
assert_no_sorry verified_typeCheck_bf_simulable
end PhysProof.Metatheory
-- ============================================================
