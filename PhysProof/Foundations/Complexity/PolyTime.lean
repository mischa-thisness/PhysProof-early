/- @dashboard
id: poly_time
label: P and NP over Mathlib's TM2 (P ⊆ NP)
phase: 10
difficulty: medium
blocks:
blockedBy:
witness_level: intended
domain: metamathematics
desc: P and NP as typed predicates over Mathlib's multi-stack Turing-machine model — Carneiro's TM2, bundled as Spelier–van Gent's FinTM2, with a Polynomial ℕ step bound — the first use of TM2ComputableInPolyTime in PhysProof, and the one direction of the relationship between the two classes that is a theorem. (i) DecisionProblem := List Bool → Bool. (ii) InP L := Nonempty (TM2ComputableInPolyTime id (fun b => [b]) L): some machine reads x on its input stack, leaves [L x] on its output stack, and does so within time.eval x.length steps for a fixed polynomial time. (iii) InNP L, the verifier form (Arora–Barak, Computational Complexity, Def. 2.1): a polynomial p and a verifier V ∈ P such that x ∈ L iff some certificate u of length EXACTLY p(|x|) has V (x ++ u) = true — plain list concatenation, no separator symbol and no pairing function, since a polynomial with natural coefficients is monotone, |x| ↦ |x| + p(|x|) is strictly increasing, and the verifier recovers the split from the total length; nothing is smuggled through the encoding. (iv) InP.toInNP and p_subset_np: P ⊆ NP with p := 0, V := L and the empty certificate. (v) p_eq_np_iff: NP ⊆ P is equivalent to P = NP, stated with no binders on either side so it cannot be the conditional-form pattern. (vi) PNeNP := ∃ L, InNP L ∧ ¬ InP L, the conjecture as a typed Prop, and pNeNP_iff: PNeNP ↔ ¬ (NP ⊆ P) — PNeNP is proved nowhere; its permanent-by-design sorry is reserved for the session-904 companion module Foundations/Metatheory/PvsNPCompiled.lean, not for this file. (vii) Inhabitation: constTrueMachine (two stacks indexed by Bool, one label, one Boolean register: peek the input; if empty push true and halt, else pop and loop — |x| + 1 steps, time := X + 1), the one-step lemmas constTrue_step_cons and constTrue_step_nil (the TM2 semantics unfolded index by index), the run constTrue_iter (induction on the input through Function.iterate_succ_apply), initList_constTrue and haltList_constTrue (Mathlib's initial and halting configurations are the hand-written stacks), the identity-alphabet lemmas map_refl_invFun_in and map_refl_invFun_out stated at the stack element types, the packaged witness constTrueComputable, and inP_const_true / inNP_const_true: the language "everything" is in P and hence in NP, so InP and InNP are exhibited non-empty and the definitions are not vacuous. Zero sorrys, zero axioms.
relevance: The Clay Mathematics Institute's statement of the problem (Cook 2000) asks whether every language whose membership certificates can be checked in polynomial time can be decided in polynomial time; this module makes that sentence a Lean Prop. The verifier definition is the one used because it is the form in which the problem is posed — Arora–Barak Def. 2.1, the certificate glued to the input, checked by a machine in P — rather than the nondeterministic-machine form, which would need a second machine model before the question could even be typed. The companion paper's thesis is that P versus NP is the polynomial-budget form of session 902's verification_asymmetry (Foundations/Interpretability/VerificationAsymmetry.lean): there, checking a certificate is computable and searching for one is not, on one predicate; here the budget is a polynomial on both sides and the question is whether the search can be brought under the same bound as the check. The one theorem is P ⊆ NP — a fast answer is a fast audit with an empty receipt; the conjecture itself is typed here and left open by design, with the honest sorry reserved for the session-904 companion Metatheory module rather than placed in this file.
diffRationale: Medium. The definitions and the class-level theorems are one-liners over Mathlib — InP is Nonempty of TM2ComputableInPolyTime, InNP is an existential over Polynomial ℕ, P ⊆ NP is the empty certificate, the two iff-theorems are propositional. The work is the constant-true machine: exhibiting a FinTM2 and proving its run means unfolding the TM2 step semantics on a concrete Stmt, which closes by congr 2; funext k; cases k <;> rfl (the stack function is compared index by index) once the configurations are written as inStacks / outStacks; the run is an induction on the input through Function.iterate_succ_apply with flip_bind_some as the one-step rewrite; and the two identity-alphabet lemmas must be stated at the stack element types constTrueMachine.Γ k₀ / Γ k₁ — Bool only up to unfolding — so that rw matches them at instances transparency inside outputsFun. Zero sorrys, zero axioms.
ref: Cook, "The complexity of theorem-proving procedures", Proc. 3rd ACM STOC, 151–158 (1971); Karp, "Reducibility among combinatorial problems", Complexity of Computer Computations, 85–103 (1972); Levin, Problemy Peredachi Informatsii 9(3), 115–116 (1973); Hartmanis & Stearns, Trans. Amer. Math. Soc. 117, 285–306 (1965); Edmonds, Canad. J. Math. 17, 449–467 (1965); Cobham, "The intrinsic computational difficulty of functions", Logic, Methodology and Philosophy of Science, North-Holland, 24–30 (1965); Arora & Barak, Computational Complexity: A Modern Approach, Cambridge (2009), Def. 2.1; Cook, "The P versus NP problem", Clay Mathematics Institute (2000); Fortnow, Commun. ACM 52(9), 78 (2009); Balbach, AFP Cook_Levin (2023); Gäher & Kunze, ITP 2021; Carneiro, Mathlib Computability/TuringMachine (TM2); Spelier & van Gent, Mathlib Computability/TuringMachine/Computable (FinTM2, TM2ComputableInPolyTime)
url: https://physproof.thisness.us/p-vs-np
links:
  - The Polynomial Haystack, Compiled (paper) | https://physproof.thisness.us/p-vs-np | paper
  - Cook 1971, The complexity of theorem-proving procedures | https://doi.org/10.1145/800157.805047 | paper
  - Cook 2000, The P versus NP problem (Clay Mathematics Institute) | https://www.claymath.org/millennium/p-vs-np/ | paper
  - Mathlib, Computability/TuringMachine/Computable (FinTM2, TM2ComputableInPolyTime) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Computability/TuringMachine/Computable.html | node
  - The Extractable Fraction, Compiled (paper) | https://physproof.thisness.us/extractable-fraction | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-09-11
-/

/- NARRATIVE
Session 902 proved the verification asymmetry in its absolute form: checking a
step-bounded certificate is computable, deciding whether one exists is not, and both
statements are about the same predicate (Foundations/Interpretability/
VerificationAsymmetry.lean). The quantitative question underneath it — how fast the
cost of the search grows with the size of the needle, the one Gödel put to von
Neumann in March 1956 — is P versus NP, and this module gives it a type. P and NP are
defined over Mathlib's multi-stack Turing-machine model, P ⊆ NP is proved, the
equivalence "NP ⊆ P iff P = NP" is proved, the conjecture P ≠ NP is stated as a Prop
and deliberately not proved, and both classes are exhibited non-empty by an explicit
machine. Zero sorrys, zero axioms.

THE MODEL (`DecisionProblem`, `InP`). A decision problem is a function
List Bool → Bool. L ∈ P means Nonempty (TM2ComputableInPolyTime id (fun b => [b]) L):
some FinTM2 — Carneiro's TM2, a finite family of stacks with a finite input alphabet and
finitely many labels and internal states, bundled by Spelier and van Gent — reads the
input string on its input stack, leaves the single symbol L x on its output stack,
and does so within time.eval x.length steps for a fixed Polynomial ℕ time. This is
the first use of TM2ComputableInPolyTime in PhysProof. That TM2-P coincides with
textbook P — single-tape, multi-tape, RAM (Arora and Barak, Ch. 1) — is the
model-robustness theorem of the field; it is cited here, not proved.

THE VERIFIER FORM (`InNP`). Arora and Barak, Definition 2.1: L ∈ NP iff there are a
polynomial p and a verifier V ∈ P such that x ∈ L exactly when some certificate u of
length exactly p(|x|) satisfies V (x ++ u) = true. Two choices are deliberate. The
certificate length is EXACT, not bounded — the textbook clause, and the one under
which the verifier can recover the split: a polynomial with natural coefficients is
monotone, so |x| ↦ |x| + p(|x|) is strictly increasing, and from the length of
x ++ u the verifier knows where x ends. Plain list concatenation, with no separator
symbol and no pairing function, therefore smuggles nothing through the encoding.
And "V ∈ P" is a clause of the definition, not a theorem: this module does not claim
that certificate checking is polynomial-time; it says NP is, by definition, the
class whose certificates are checked in P.

P ⊆ NP (`InP.toInNP`, `p_subset_np`). Take p := 0, V := L, and the empty
certificate: x ∈ L iff L (x ++ []) = true. The one direction of the relationship
between the two classes that is a theorem, and it is a short one.

NP ⊆ P IS P = NP (`p_eq_np_iff`). The problem is usually written P ≠ NP and usually
attacked as "is NP ⊆ P"; the equivalence of the two readings is exactly P ⊆ NP
again. The statement has no binders, so it does not have the shape the
conditional-form detector flags — it does not take its conclusion as a hypothesis.

THE CONJECTURE, TYPED AND OPEN (`PNeNP`, `pNeNP_iff`). PNeNP := ∃ L, InNP L ∧ ¬ InP L
is the Prop; pNeNP_iff identifies it with ¬ (NP ⊆ P). Nothing here proves PNeNP or
its negation. Its honest home is a permanent-by-design sorry reserved for the
session-904 companion module Foundations/Metatheory/PvsNPCompiled.lean, alongside the
paper; this file carries the definitions and the theorems that surround the open
problem, and no sorry.

INHABITATION (`constTrueMachine` through `inNP_const_true`). A class no machine
inhabits is a vacuous class, so the module exhibits one. constTrueMachine has two
stacks indexed by Bool (false = input, true = output), one label, one Boolean
register, and a single instruction block: peek the input stack; if it is empty, push
true on the output stack and halt; otherwise pop one symbol and loop. On input x it
halts after exactly |x| + 1 steps with [true] on the output stack, so time := X + 1
bounds it. The run is proved by induction on the input: constTrue_step_cons and
constTrue_step_nil unfold one step of the TM2 semantics (congr 2; funext k;
cases k <;> rfl — the stack function is compared index by index), constTrue_iter
iterates through Function.iterate_succ_apply with flip_bind_some as the one-step
rewrite, and initList_constTrue / haltList_constTrue identify Mathlib's initial and
halting configurations with the hand-written stacks. The alphabet equivalences are
Equiv.refl Bool, and map_refl_invFun_in / map_refl_invFun_out state the identity maps
at the stack element types constTrueMachine.Γ k₀ and Γ k₁ — Bool only up to
unfolding — so that rw matches them at instances transparency inside outputsFun.
The result: the language "everything" is in P (inP_const_true), hence in NP
(inNP_const_true). constTrueComputable is noncomputable only because its time field
is a Polynomial ℕ, whose ring operations are noncomputable in Mathlib — the reason
Mathlib's own idComputableInPolyTime sits in a noncomputable section; the machine
itself is an ordinary def.

WHAT IS NOT CLAIMED. (1) Model robustness — TM2-P = textbook P — is cited, not
proved. (2) "Checking the certificate is in P" is part of the definition of NP, not a
theorem about checking. (3) Closure now lives in the sibling PolyTimeClosure.lean:
its actual machine constructions prove preprocessing and complement closure
without changing InP. Mathlib's generic comp declaration remains proof_wanted. (4) No bridge from
TM2ComputableInPolyTime to Computable or Nat.Partrec is built, so no problem is shown
to lie outside P — not even an undecidable one. (5) SAT ∈ NP at the machine level is
not proved: it needs a TM2 CNF evaluator, a named build-queue item. (6) Cook–Levin —
SAT is NP-complete (Cook 1971, Levin 1973; Karp's 21 reductions, 1972) — is cited,
not formalized; it has been mechanized in Isabelle (Balbach, AFP Cook_Levin, 2023)
and in Coq (Gäher and Kunze, ITP 2021), and neither is imported here.
-/

/- PLAIN
Session 902 asked whether a needle can be checked and whether a haystack can be searched at all; this file asks the same two questions with a stopwatch running. P is the set of yes-or-no questions a machine can settle in a number of steps that grows only polynomially with the length of the question — the questions with a fast direct answer. NP is the set where a claimed "yes" can be CHECKED that fast, provided someone hands you a receipt of a fixed polynomial length stapled to the question — the questions with a fast audit. Every question with a fast answer has a fast audit: hand over an empty receipt and re-run the answer. So P sits inside NP, and that is the one theorem here. Whether every fast audit hides a fast answer is P versus NP. This file writes that question down as a statement the kernel can read, proves that "NP fits inside P" says the same thing as "P equals NP", shows that neither box is empty by building a tiny two-stack machine that says yes to everything in one pass over its input, and then stops. It does not answer the question, and it does not pretend to.
confidence: 78
breaks: "fast" means a polynomial step bound on one specific machine model (Mathlib's multi-stack TM2), and the receipt is a bit string of exactly p(|x|) bits glued onto the input, not a document a person would read; "fast audit" is the definition of NP, not a theorem about auditing; and the file proves nothing about whether any question lies outside P, so the picture of two nested boxes with a possibly-empty ring between them is the shape of the conjecture, not a result.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="6" y="20" width="68" height="54" rx="4" stroke="var(--amber)"/>
  <rect x="12" y="36" width="32" height="32" rx="3" stroke="var(--green)"/>
  <text x="24" y="56" font-size="10" fill="var(--green)" stroke="none">P</text>
  <text x="54" y="32" font-size="9" fill="var(--amber)" stroke="none">NP</text>
  <path d="M46 52 L64 52" stroke="var(--text3)" stroke-dasharray="2 2"/>
  <text x="52" y="66" font-size="11" fill="var(--red)" stroke="none">?</text>
  <circle cx="14" cy="10" r="5.5" stroke="var(--text2)"/>
  <line x1="14" y1="10" x2="14" y2="6.5" stroke="var(--text2)"/>
  <line x1="14" y1="10" x2="16.8" y2="11.6" stroke="var(--text2)"/>
  <line x1="14" y1="3.5" x2="14" y2="1.8" stroke="var(--text2)"/>
  <rect x="44" y="4" width="24" height="10" rx="1" stroke="var(--text3)"/>
  <line x1="48" y1="8" x2="60" y2="8" stroke="var(--text3)"/>
  <line x1="48" y1="11" x2="56" y2="11" stroke="var(--text3)"/>
  <text x="24" y="14" font-size="7" fill="var(--text3)" stroke="none">x ++ u</text>
</svg>
-/

/- REFERENCES
PAPER: Cook, "The complexity of theorem-proving procedures", Proc. 3rd Annual ACM Symposium on Theory of Computing (STOC), 151–158 (1971)
  url: https://doi.org/10.1145/800157.805047
  doi: 10.1145/800157.805047
  "The paper that posed P versus NP and proved SAT NP-complete; the source of the conjecture typed here as `PNeNP`. Cook–Levin is cited, not formalized."

PAPER: Karp, "Reducibility among combinatorial problems", in Miller & Thatcher (eds.), Complexity of Computer Computations, Plenum, 85–103 (1972)
  url: https://doi.org/10.1007/978-1-4684-2001-2_9
  doi: 10.1007/978-1-4684-2001-2_9
  "The 21 NP-complete problems and the notation P / NP; polynomial-time reducibility, which this module does not define."

PAPER: Levin, "Universal sequential search problems", Problemy Peredachi Informatsii 9(3), 115–116 (1973)
  url: http://www.mathnet.ru/eng/ppi914
  "The independent discovery of NP-completeness (universal search problems); no DOI — the Mathnet record is the primary locator."

PAPER: Hartmanis & Stearns, "On the computational complexity of algorithms", Trans. Amer. Math. Soc. 117, 285–306 (1965)
  url: https://doi.org/10.1090/S0002-9947-1965-0170805-7
  doi: 10.1090/S0002-9947-1965-0170805-7
  "Time complexity as a function of input length on a Turing machine — the notion `TM2ComputableInPolyTime.time` evaluated at `(ea a).length` makes precise."

PAPER: Edmonds, "Paths, trees, and flowers", Canad. J. Math. 17, 449–467 (1965)
  url: https://doi.org/10.4153/CJM-1965-045-4
  doi: 10.4153/CJM-1965-045-4
  "Polynomial time as the criterion of a 'good' algorithm; with Cobham, the origin of identifying tractability with `P`."

PAPER: Cobham, "The intrinsic computational difficulty of functions", in Bar-Hillel (ed.), Logic, Methodology and Philosophy of Science: Proceedings of the 1964 International Congress, North-Holland, 24–30 (1965)
  "The polynomial-time computable functions defined machine-independently; the model robustness `InP` relies on and cites."

TEXTBOOK: Arora & Barak, Computational Complexity: A Modern Approach, Cambridge University Press (2009), ISBN 978-0-521-42426-4
  url: https://theory.cs.princeton.edu/complexity/
  "Definition 2.1 is `InNP` verbatim — a polynomial p and a verifier in P with a certificate of length exactly p(|x|); Ch. 1 is the model-robustness result cited, not proved, for `InP`."

PAPER: Cook, "The P versus NP problem", Clay Mathematics Institute, Millennium Prize problem description (2000)
  url: https://www.claymath.org/millennium/p-vs-np/
  "The official statement of the open problem; `PNeNP` is its conclusion as a Lean `Prop`, and `pNeNP_iff` / `p_eq_np_iff` are the two readings the description moves between."

PAPER: Fortnow, "The status of the P versus NP problem", Commun. ACM 52(9), 78–86 (2009)
  url: https://doi.org/10.1145/1562164.1562186
  doi: 10.1145/1562164.1562186
  "Survey of what is and is not known about the problem; the reason this file types the conjecture and stops."

PAPER: Balbach, "Cook–Levin theorem", Archive of Formal Proofs (2023)
  url: https://www.isa-afp.org/entries/Cook_Levin.html
  "The Isabelle mechanization of Cook–Levin over its own multi-tape machine model; not imported, cited as the state of the art this module does not reach."

PAPER: Gäher & Kunze, "Mechanising Complexity Theory: The Cook-Levin Theorem in Coq", ITP 2021, LIPIcs 193, 20:1–20:18 (2021)
  url: https://doi.org/10.4230/LIPIcs.ITP.2021.20
  doi: 10.4230/LIPIcs.ITP.2021.20
  "The Coq mechanization of Cook–Levin over the call-by-value λ-calculus; the second existing formalization, also not imported."

PAPER: Carneiro, Mathlib `Computability/TuringMachine` (TM0, TM1, TM2); Spelier & van Gent, Mathlib `Computability/TuringMachine/Computable` (`FinTM2`, `TM2ComputableInPolyTime`)
  url: https://leanprover-community.github.io/mathlib4_docs/Mathlib/Computability/TuringMachine/Computable.html
  "The machine model `InP` is defined over; `TM2ComputableInPolyTime.comp` is a `proof_wanted` there, the sibling FiniteComposition.lean supplies the construction in-house."
-/

import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

/-!
# PhysProof.Foundations.Complexity.PolyTime

`P` and `NP` over Mathlib's multi-stack Turing-machine model, the inclusion
`P ⊆ NP`, the equivalence `NP ⊆ P ↔ P = NP`, the conjecture `P ≠ NP` typed and
left open, and a constant-true machine exhibiting both classes non-empty.
Companion paper (session 904): *The Polynomial Haystack, Compiled*
(`Papers/p-vs-np/`), the polynomial-budget form of session 902's `verification_asymmetry`
(`Foundations/Interpretability/VerificationAsymmetry.lean`).

Setting: Mathlib's `Turing.FinTM2` (Carneiro's TM2, bundled by Spelier and
van Gent) and `Turing.TM2ComputableInPolyTime`, whose step bound is a
`Polynomial ℕ` evaluated at the input length. This is the first use of
`TM2ComputableInPolyTime` in PhysProof.

## Main definitions

- `DecisionProblem` : `List Bool → Bool`
- `InP L` : `Nonempty (TM2ComputableInPolyTime id (fun b => [b]) L)`
- `InNP L` : the verifier form, Arora–Barak Def. 2.1 —
  `∃ p V, InP V ∧ ∀ x, L x = true ↔ ∃ u, u.length = p.eval x.length ∧ V (x ++ u) = true`
- `PNeNP` : `∃ L, InNP L ∧ ¬ InP L` — the conjecture, typed, NOT proved
- `constTrueMachine`, `inStacks`, `outStacks` : the two-stack witness and its configurations
- `constTrueComputable` : the packaged `TM2ComputableInPolyTime` witness
  (`noncomputable` because its `time` is a `Polynomial ℕ`)

## Main results

| Theorem | Reading |
|---|---|
| `InP.toInNP`, `p_subset_np` | `P ⊆ NP`: `p := 0`, `V := L`, the empty certificate |
| `p_eq_np_iff` | `NP ⊆ P ↔ P = NP` |
| `pNeNP_iff` | `PNeNP ↔ ¬ (NP ⊆ P)` |
| `flip_bind_some` | one step of the `Option`-monadic iteration, by `rfl` |
| `constTrue_step_cons`, `constTrue_step_nil` | one step of the machine on a non-empty / empty input |
| `constTrue_iter` | the run: `l.length + 1` steps from `inStacks l` to `outStacks` |
| `initList_constTrue`, `haltList_constTrue` | Mathlib's initial / halting configurations are the hand-written ones |
| `map_refl_invFun_in`, `map_refl_invFun_out` | the identity alphabets, stated at the stack element types |
| `inP_const_true`, `inNP_const_true` | "everything" is in `P`, hence in `NP`: neither class is vacuous |

## What is not claimed

- Model robustness (TM2-P = textbook P; Arora–Barak Ch. 1) is cited, not proved.
- "Checking the certificate is in `P`" is a clause of `InNP`, not a theorem.
- Composition and complement closure are proved in `PolyTimeClosure.lean`
  (OpenAI integration, s920), on exactly the InP definition in this file.
- No bridge from `TM2ComputableInPolyTime` to `Computable` / `Nat.Partrec`
  is built, so no problem is shown to lie outside `P`.
- `SAT ∈ NP` at the machine level is not proved (a TM2 CNF evaluator is a
  named build-queue item); Cook–Levin is cited (Cook 1971, Levin 1973;
  mechanized in Isabelle/AFP `Cook_Levin`, Balbach 2023, and in Coq, Gäher &
  Kunze ITP 2021), not formalized.
- `PNeNP` is proved nowhere. Its permanent-by-design `sorry` is reserved for
  the session-904 companion module `Foundations/Metatheory/PvsNPCompiled.lean`,
  not for this file, which has zero sorrys.
-/

namespace PhysProof.Complexity

/-! ## The two classes -/

/-- **A decision problem over binary strings.** A language `L ⊆ {0,1}*`,
    represented by its characteristic function `List Bool → Bool`; `x ∈ L` is
    `L x = true`. This is the object both `InP` and `InNP` classify. -/
abbrev DecisionProblem := List Bool → Bool

/-- **`L ∈ P`.** Some multi-stack Turing machine decides `L` within a polynomial
    number of steps: `Nonempty` of Mathlib's `Turing.TM2ComputableInPolyTime` at
    the identity input encoding `fun x => x`, the one-symbol output encoding
    `fun b => [b]`, and the function `L`. Unfolded, that is a bundled `FinTM2`
    (Carneiro's TM2 — finitely many stacks, a finite input alphabet, finitely many
    labels and internal states — bundled by Spelier and van Gent), alphabet
    equivalences to `Bool` on the input and output stacks, a `time : Polynomial ℕ`,
    and a proof that on every input `x` the machine halts with `[L x]` on its
    output stack within `time.eval x.length` steps. First use of
    `TM2ComputableInPolyTime` in PhysProof.

    `Nonempty` rather than the structure itself so that `InP L` is a `Prop`: a
    machine is data, membership in `P` is a proposition. Model robustness — that
    TM2-P coincides with single-tape P (Arora–Barak, *Computational Complexity*,
    Ch. 1) — is cited, not proved. -/
def InP (L : DecisionProblem) : Prop :=
  Nonempty (Turing.TM2ComputableInPolyTime (fun x : List Bool => x) (fun b : Bool => [b]) L)

/-- **`L ∈ NP`, verifier form** (Arora–Barak, *Computational Complexity* (2009),
    Definition 2.1). There are a polynomial `p` and a verifier `V ∈ P` such that
    `x ∈ L` iff some certificate `u` with `u.length = p.eval x.length` — EXACTLY,
    the textbook clause — has `V (x ++ u) = true`.

    The certificate is glued to the input by plain list concatenation: no
    separator symbol, no pairing function. Nothing is smuggled through the
    encoding, because `(x ++ u).length = x.length + p.eval x.length` and, a
    polynomial with natural coefficients being monotone, `n ↦ n + p.eval n` is
    strictly increasing — so the verifier recovers where `x` ends from the total
    length alone. Uniqueness of this split is proved in
    `CookLevin/Encoding.lean` by `exactConcatenation_injective`; a polynomial-time
    TM2 conversion to the source's framed encoding remains separate work.

    "`V ∈ P`" is a clause of this definition, not a theorem: the module does not
    claim that checking certificates is polynomial-time, it defines `NP` as the
    class whose certificates are checked in `P`. -/
def InNP (L : DecisionProblem) : Prop :=
  ∃ (p : Polynomial ℕ) (V : DecisionProblem), InP V ∧
    ∀ x, L x = true ↔ ∃ u : List Bool, u.length = p.eval x.length ∧ V (x ++ u) = true

/-! ## P ⊆ NP -/

/-- **`P ⊆ NP`, pointwise.** A language decided in polynomial time is verified in
    polynomial time with `p := 0`, `V := L`, and the empty certificate: `x ∈ L`
    iff `L (x ++ []) = true`. The one direction of the relationship between the
    two classes that is a theorem. -/
theorem InP.toInNP {L : DecisionProblem} (h : InP L) : InNP L := by
  refine ⟨0, L, h, fun x => ?_⟩
  constructor
  · intro hx
    exact ⟨[], by simp, by simpa using hx⟩
  · rintro ⟨u, hu, hV⟩
    simp only [Polynomial.eval_zero, List.length_eq_zero_iff] at hu
    subst hu
    simpa using hV

/-- **`P ⊆ NP`.** `InP.toInNP` quantified over all decision problems. -/
theorem p_subset_np : ∀ L : DecisionProblem, InP L → InNP L := fun _ h => h.toInNP

/-- **`NP ⊆ P` is `P = NP`.** The reverse inclusion is equivalent to the equality
    of the two classes, because the forward inclusion `p_subset_np` is free.
    Stated without binders on either side, so the theorem does not take its
    conclusion as a hypothesis — it is not the conditional-form pattern
    (`PROTOCOLS.md` § Honest-Count Framework); it is the equivalence of two
    readings of the same open problem. -/
theorem p_eq_np_iff :
    (∀ L : DecisionProblem, InNP L → InP L) ↔ (∀ L : DecisionProblem, InP L ↔ InNP L) :=
  ⟨fun h L => ⟨p_subset_np L, h L⟩, fun h L hL => (h L).2 hL⟩

/-! ## The conjecture, typed -/

/-- **The conjecture `P ≠ NP`, as a `Prop`.** Some language is verified in
    polynomial time but decided in none: `∃ L, InNP L ∧ ¬ InP L` (Cook, "The P
    versus NP problem", Clay Mathematics Institute (2000); Cook 1971; Levin 1973).
    This file PROVES NOTHING about `PNeNP` — neither it nor its negation. Its
    honest home is a permanent-by-design `sorry` reserved for the session-904
    companion module `Foundations/Metatheory/PvsNPCompiled.lean`; here it is only
    typed, so that `pNeNP_iff` can relate it to the inclusion `p_eq_np_iff`
    speaks about. -/
def PNeNP : Prop := ∃ L : DecisionProblem, InNP L ∧ ¬ InP L

/-- **`P ≠ NP` is `¬ (NP ⊆ P)`.** The existential form of the conjecture and the
    failure of the reverse inclusion are the same statement; with `p_eq_np_iff`,
    `PNeNP ↔ ¬ (P = NP)` follows. Classical (`by_contra`), as the direction from
    `¬ ∀` to `∃` must be. -/
theorem pNeNP_iff : PNeNP ↔ ¬ (∀ L : DecisionProblem, InNP L → InP L) := by
  constructor
  · rintro ⟨L, hNP, hP⟩ h
    exact hP (h L hNP)
  · intro h
    by_contra hne
    apply h
    intro L hL
    by_contra hP
    exact hne ⟨L, hL, hP⟩

/-! ## Inhabitation: the constant-true machine -/

/-- **The constant-true machine.** Two stacks indexed by `Bool` (`false` = input,
    `true` = output), one label, one Boolean register, and a single instruction
    block: peek the input stack — if it is empty, push `true` on the output stack,
    reset the register and halt; otherwise pop one symbol and loop. On input `x`
    it halts after exactly `x.length + 1` steps with `[true]` on the output stack,
    so it decides the language "everything" in linear time. It is the witness
    that `InP` (hence `InNP`) is not a vacuous class. -/
def constTrueMachine : Turing.FinTM2 where
  K := Bool
  k₀ := false
  k₁ := true
  Γ := fun _ => Bool
  Λ := Unit
  main := ()
  σ := Bool
  initialState := false
  m := fun _ =>
    Turing.TM2.Stmt.peek false (fun _ h => h.isNone)
      (Turing.TM2.Stmt.branch (fun v => v)
        (Turing.TM2.Stmt.push true (fun _ => true)
          (Turing.TM2.Stmt.load (fun _ => false) Turing.TM2.Stmt.halt))
        (Turing.TM2.Stmt.pop false (fun v _ => v) (Turing.TM2.Stmt.goto (fun _ => ()))))

/-- Stack contents with input `l` on the input stack and an empty output stack —
    the machine's configuration before it starts and after each pop. -/
def inStacks (l : List Bool) : ∀ k : Bool, List (constTrueMachine.Γ k) :=
  fun k => bif k then [] else l

/-- Stack contents with an empty input stack and `[true]` on the output stack —
    the machine's halting configuration. -/
def outStacks : ∀ k : Bool, List (constTrueMachine.Γ k) :=
  fun k => bif k then [true] else []

/-- One step of the `Option`-monadic iteration Mathlib's `EvalsToInTime` uses:
    `flip bind f (some c) = f c`, by `rfl`. Stated once so the run lemma can
    rewrite with it instead of unfolding `bind` in place. -/
theorem flip_bind_some {σ : Type} (f : σ → Option σ) (c : σ) :
    flip bind f (some c) = f c := rfl

/-- **One step on a non-empty input.** Peek sees a symbol, the branch takes the
    pop arm, and the machine loops with the input shortened by one; register and
    label are unchanged. The TM2 semantics is unfolded by comparing the stack
    function index by index (`congr 2; funext k; cases k <;> rfl`). -/
theorem constTrue_step_cons (b : Bool) (l : List Bool) :
    constTrueMachine.step ⟨some (), false, inStacks (b :: l)⟩ =
      some ⟨some (), false, inStacks l⟩ := by
  change some (Turing.TM2.Cfg.mk (some ()) false _) = some (Turing.TM2.Cfg.mk (some ()) false _)
  congr 2
  funext k
  cases k <;> rfl

/-- **One step on the empty input.** Peek sees nothing, the branch takes the push
    arm, `true` lands on the output stack, and the label becomes `none`: the
    machine halts. -/
theorem constTrue_step_nil :
    constTrueMachine.step ⟨some (), false, inStacks []⟩ =
      some ⟨none, false, outStacks⟩ := by
  change some (Turing.TM2.Cfg.mk none false _) = some (Turing.TM2.Cfg.mk none false _)
  congr 2
  funext k
  cases k <;> rfl

/-- **The full run.** From the configuration on input `l`, exactly `l.length + 1`
    iterations of the step function reach the halting configuration. Induction on
    `l` through `Function.iterate_succ_apply`, one step lemma per case. -/
theorem constTrue_iter (l : List Bool) :
    (flip bind constTrueMachine.step)^[l.length + 1]
      (some ⟨some (), false, inStacks l⟩) = some ⟨none, false, outStacks⟩ := by
  induction l with
  | nil =>
    rw [Function.iterate_succ_apply, flip_bind_some, constTrue_step_nil]
    rfl
  | cons b l ih =>
    rw [List.length_cons, Function.iterate_succ_apply, flip_bind_some, constTrue_step_cons]
    exact ih

/-- Mathlib's initial configuration `Turing.initList` on input `l` is the
    hand-written `inStacks l` configuration: input on the `k₀ = false` stack, the
    other stack empty, label `some ()`, register `false`. -/
theorem initList_constTrue (l : List Bool) :
    Turing.initList constTrueMachine l = ⟨some (), false, inStacks l⟩ := by
  change Turing.TM2.Cfg.mk _ _ _ = _
  congr 1
  funext k
  cases k <;> rfl

/-- Mathlib's halting configuration `Turing.haltList` with output `[true]` is the
    hand-written `outStacks` configuration, label `none`. -/
theorem haltList_constTrue :
    Turing.haltList constTrueMachine [true] = ⟨none, false, outStacks⟩ := by
  change Turing.TM2.Cfg.mk _ _ _ = _
  congr 1
  funext k
  cases k <;> rfl

/-- **The identity input alphabet, read at the input stack's element type.**
    `constTrueMachine.Γ constTrueMachine.k₀` is `Bool` only up to unfolding, so
    `List.map (Equiv.refl Bool).invFun x = x` is stated at that type: this is what
    lets `rw` match it, at instances transparency, inside
    `constTrueComputable.outputsFun`. -/
theorem map_refl_invFun_in (x : List Bool) :
    (List.map (Equiv.refl Bool).invFun x :
      List (constTrueMachine.Γ constTrueMachine.k₀)) = x := by
  induction x with
  | nil => rfl
  | cons b l ih => rw [List.map_cons, ih]; rfl

/-- **The identity output alphabet, read at the output stack's element type.**
    The output-side twin of `map_refl_invFun_in`, for the single symbol `[true]`. -/
theorem map_refl_invFun_out :
    (List.map (Equiv.refl Bool).invFun [true] :
      List (constTrueMachine.Γ constTrueMachine.k₁)) = [true] := rfl

/-- **The constant-true function is computable in polynomial (indeed linear)
    time.** The packaged witness: `constTrueMachine`, the identity alphabet
    equivalences, `time := X + 1`, and for every input `x` the run `constTrue_iter`
    in `x.length + 1 ≤ (X + 1).eval x.length` steps.

    `noncomputable` only because the `time` field is a `Polynomial ℕ`, whose ring
    operations are noncomputable in Mathlib — the same reason Mathlib's own
    `idComputableInPolyTime` lives in a `noncomputable section`. The machine
    `constTrueMachine` itself is an ordinary `def`. -/
noncomputable def constTrueComputable :
    Turing.TM2ComputableInPolyTime (fun x : List Bool => x) (fun b : Bool => [b])
      (fun _ : List Bool => true) where
  tm := constTrueMachine
  inputAlphabet := Equiv.refl Bool
  outputAlphabet := Equiv.refl Bool
  time := Polynomial.X + 1
  outputsFun x := by
    refine
      { steps := x.length + 1
        evals_in_steps := ?_
        steps_le_m := ?_ }
    · change (flip bind constTrueMachine.step)^[x.length + 1]
          (some (Turing.initList constTrueMachine (List.map (Equiv.refl Bool).invFun x))) =
        some (Turing.haltList constTrueMachine (List.map (Equiv.refl Bool).invFun [true]))
      rw [map_refl_invFun_in, map_refl_invFun_out, initList_constTrue, constTrue_iter]
      exact (congrArg some haltList_constTrue).symm
    · simp [Polynomial.eval_add, Polynomial.eval_X, Polynomial.eval_one]

/-- **`P` is inhabited.** The language "everything", `fun _ => true`, is in `P`:
    `constTrueComputable` is the machine. So `InP` is not a vacuous predicate. -/
theorem inP_const_true : InP (fun _ : List Bool => true) := ⟨constTrueComputable⟩

/-- **`NP` is inhabited.** The same language, through `InP.toInNP`: `p := 0`,
    `V := fun _ => true`, the empty certificate. -/
theorem inNP_const_true : InNP (fun _ : List Bool => true) := inP_const_true.toInNP

/-! ## Axiom trace -/

-- @audit type:axiom-trace axioms:propext,Quot.sound,Classical.choice
#print axioms p_subset_np
-- @audit type:axiom-trace axioms:propext,Quot.sound,Classical.choice
#print axioms p_eq_np_iff
-- @audit type:axiom-trace axioms:propext,Quot.sound,Classical.choice
#print axioms pNeNP_iff
-- @audit type:axiom-trace axioms:propext,Quot.sound,Classical.choice
#print axioms inP_const_true
-- @audit type:axiom-trace axioms:propext,Quot.sound,Classical.choice
#print axioms inNP_const_true

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (InP)
#check (InNP)
#check (InP.toInNP)
#check (p_subset_np)
#check (p_eq_np_iff)
#check (PNeNP)
#check (pNeNP_iff)
#check (constTrueMachine)
#check (constTrueComputable)
#check (inP_const_true)
#check (inNP_const_true)

/-- The language "everything" is in `P`. -/
example : InP (fun _ => true) := inP_const_true

/-- The language "everything" is in `NP`. -/
example : InNP (fun _ => true) := inNP_const_true

/-- The two readings of the conjecture agree. -/
example : PNeNP ↔ ¬ (∀ L : DecisionProblem, InNP L → InP L) := pNeNP_iff

/-- The linear time bound evaluates as expected: `(X + 1).eval 5 = 6`. -/
example : (Polynomial.X + 1 : Polynomial ℕ).eval 5 = 6 := by simp

/-- The empty certificate's length bound: the zero polynomial evaluates to `0`. -/
example : (0 : Polynomial ℕ).eval 7 = 0 := by simp

/-- One concrete step: on input `[true, false]` the machine pops one symbol. -/
example : constTrueMachine.step ⟨some (), false, inStacks [true, false]⟩ =
    some ⟨some (), false, inStacks [false]⟩ := constTrue_step_cons true [false]

/-- One concrete step: on the empty input the machine pushes `true` and halts. -/
example : constTrueMachine.step ⟨some (), false, inStacks []⟩ =
    some ⟨none, false, outStacks⟩ := constTrue_step_nil

/-- A concrete run: input `[true, false]` halts in `3 = 2 + 1` steps. -/
example : (flip bind constTrueMachine.step)^[3]
    (some ⟨some (), false, inStacks [true, false]⟩) = some ⟨none, false, outStacks⟩ :=
  constTrue_iter [true, false]

/-- The length arithmetic behind the exact-length clause of `InNP`: a certificate
    of length `p.eval x.length` glued onto `x` has total length
    `x.length + p.eval x.length`. -/
example (p : Polynomial ℕ) (x u : List Bool) (hu : u.length = p.eval x.length) :
    (x ++ u).length = x.length + p.eval x.length := by
  simp [hu]

/-- Negative control on the certificate clause: with `V := fun _ => false`, no
    certificate of any length is accepted. -/
example (p : Polynomial ℕ) (x : List Bool) :
    ¬ ∃ u : List Bool, u.length = p.eval x.length ∧ (fun _ : List Bool => false) (x ++ u) = true := by
  rintro ⟨u, _, hV⟩
  simp at hV

end PhysProof.Complexity

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof.Complexity
assert_no_sorry DecisionProblem
assert_no_sorry InP
assert_no_sorry InNP
assert_no_sorry InP.toInNP
assert_no_sorry p_subset_np
assert_no_sorry p_eq_np_iff
assert_no_sorry PNeNP
assert_no_sorry pNeNP_iff
assert_no_sorry constTrueMachine
assert_no_sorry inStacks
assert_no_sorry outStacks
assert_no_sorry flip_bind_some
assert_no_sorry constTrue_step_cons
assert_no_sorry constTrue_step_nil
assert_no_sorry constTrue_iter
assert_no_sorry initList_constTrue
assert_no_sorry haltList_constTrue
assert_no_sorry map_refl_invFun_in
assert_no_sorry map_refl_invFun_out
assert_no_sorry constTrueComputable
assert_no_sorry inP_const_true
assert_no_sorry inNP_const_true
assert_pure_kernel DecisionProblem
assert_pure_kernel InP
assert_pure_kernel InNP
assert_pure_kernel InP.toInNP
assert_pure_kernel p_subset_np
assert_pure_kernel p_eq_np_iff
assert_pure_kernel PNeNP
assert_pure_kernel pNeNP_iff
assert_pure_kernel constTrueMachine
assert_pure_kernel inStacks
assert_pure_kernel outStacks
assert_pure_kernel flip_bind_some
assert_pure_kernel constTrue_step_cons
assert_pure_kernel constTrue_step_nil
assert_pure_kernel constTrue_iter
assert_pure_kernel initList_constTrue
assert_pure_kernel haltList_constTrue
assert_pure_kernel map_refl_invFun_in
assert_pure_kernel map_refl_invFun_out
assert_pure_kernel constTrueComputable
assert_pure_kernel inP_const_true
assert_pure_kernel inNP_const_true
end PhysProof.Complexity
-- ============================================================
