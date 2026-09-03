/- @dashboard
id: verification_asymmetry
label: Verification Asymmetry (the needle and the haystack)
phase: 10
difficulty: medium
blocks:
blockedBy: gap_undecidability, cogarch_bisim_undecidable, bf_it_from_bit
witness_level: intended
domain: metamathematics
desc: The needle-and-haystack asymmetry behind Tegmark's formal-verification programme, proved from Mathlib's computability library. (i) Checking a step-bounded certificate — fuel k, code c, input n ↦ evaln k c n — is computable, indeed primitive recursive (certificate_check_computable); (ii) deciding whether ANY certificate exists, i.e. whether eval c n halts, is not (certificate_search_uncomputable, the halting problem, for every n); (iii) the two are the same object — eval c n halts iff some fuel k certifies a value (certificate_iff_halts); (iv) Rice's theorem: whether an exported program computes the same function as a fixed program c₀ is undecidable as soon as any program differs from c₀ (export_equivalence_undecidable), so self-export cannot be self-verified by a uniform procedure — transparency has to be architected; (v) the decidable half: on a finite input set with a fixed fuel budget, agreement is a finite conjunction of Option ℕ equalities and its Decidable instance is inferred (FuelBoundedAgree), agreement at every finite budget is exactly extensional equality (eval_eq_of_forall_fuelBoundedAgree), and at fuel 0 every pair agrees vacuously — the specification gap in miniature (fuelBoundedAgree_of_fuel_zero). Zero sorrys, zero axioms.
relevance: Tegmark's IPAM 2026 lecture (42:14–43:15) grounds provable safety in one asymmetry — "much harder to find a needle in a haystack than to verify that it's a needle … the only thing you have to understand is the statement of the theorem or the spec and the 300 line little proof checker" — and its Asymptotic Internal Transparency Conjecture (37:03–38:36) adds that an extractable fraction → 1 is "possible to architect". Both halves of the asymmetry are theorems here, about one predicate; and Rice's theorem is why the conjecture's "architect" clause is load-bearing rather than decorative. The finite, decidable regime is where PhysProof's own it_from_bit closes by pure-kernel decide (docs/AXIOM-LEDGER.md §3: 10³–10⁶ interpreter steps).
diffRationale: Medium. All content is one-line applications of Mathlib — primrec_evaln.to_comp, ComputablePred.halting_problem, ComputablePred.rice₂, evaln_sound/evaln_complete — but the Rice instance needs the set-membership bookkeeping written out and the FuelBoundedAgree layer needs care about what the kernel can and cannot unfold (Mathlib's evaln is well-founded-compiled, so concrete instances close by its equation lemmas, not by decide). Zero sorrys, zero axioms.
ref: Tegmark & Omohundro, arXiv:2309.01933 (2023) §3, §5; Dalrymple et al., arXiv:2405.06624 (2024); Church, Am. J. Math. 58, 345 (1936); Turing, Proc. LMS s2-42, 230 (1936); Rice, Trans. AMS 74, 358 (1953); Gödel to von Neumann, 20 March 1956; Carneiro, arXiv:2403.14064 (2024); Tegmark, IPAM 2026 lecture 37:03–38:36 and 42:14–43:15
url: https://physproof.thisness.us/extractable-fraction
links:
  - The Extractable Fraction, Compiled (paper) | https://physproof.thisness.us/extractable-fraction | paper
  - Tegmark & Omohundro 2023, Provably safe systems | https://arxiv.org/abs/2309.01933 | paper
  - Dalrymple et al. 2024, Towards Guaranteed Safe AI | https://arxiv.org/abs/2405.06624 | paper
  - Rice 1953, Classes of recursively enumerable sets and their decision problems | https://doi.org/10.1090/S0002-9947-1953-0053041-6 | paper
  - Carneiro 2024, Lean4Lean | https://arxiv.org/abs/2403.14064 | paper
  - Tegmark, IPAM 2026 lecture (YouTube nRrt7AczYV4) | https://www.youtube.com/watch?v=nRrt7AczYV4 | paper
-/

/- NARRATIVE
Tegmark's IPAM 2026 lecture (42:14–43:15) rests its formal-verification programme
on one asymmetry: "discovering a proof … is a search problem … much harder to find a
needle in a haystack than to verify that it's a needle", so that "the only thing you
have to understand is the statement of the theorem or the spec and the 300 line
little proof checker". Tegmark and Omohundro (arXiv:2309.01933) make the same point
with MetaMath's verifier — §3: "only 300 lines of Python, runs in linear time"; §5:
"it can be notoriously difficult to find proofs, they are fast and simple to verify"
— and Dalrymple et al. (arXiv:2405.06624) with a verifier of "a few hundred lines".
This module states the asymmetry as two theorems about one object and proves both
from Mathlib's computability library.

THE NEEDLE IS CHEAP TO CHECK (`certificate_check_computable`). A certificate that
program c halts on input n is a fuel bound k together with the value that the
step-bounded evaluator evaln k c n returns. Mathlib's evaln is primitive recursive
(primrec_evaln), hence computable: the checker's half of the trusted base is not
merely small, it is certified by Mathlib.

THE HAYSTACK CANNOT BE SEARCHED (`certificate_search_uncomputable`). Whether ANY
certificate exists — whether eval c n halts — is the halting problem (Turing 1936;
Church 1936). Mathlib's ComputablePred.halting_problem says no computable predicate
decides it, for every fixed input n.

THEY ARE THE SAME OBJECT (`certificate_iff_halts`). eval c n halts iff there are k
and x with x ∈ evaln k c n — this is evaln_sound together with evaln_complete. So the
two theorems do not talk past each other: the very predicate whose instances are
cheaply checkable is the one no procedure decides. That is the needle/haystack
asymmetry in its absolute form. Its quantitative form — how fast the cost of search
grows with the size of the needle — is the question Gödel put to von Neumann in his
letter of 20 March 1956, before P vs NP had a name; the undecidable case here is the
limit that question sits beneath.

RICE, FOR SELF-EXPORT (`export_equivalence_undecidable`). The lecture's Asymptotic
Internal Transparency Conjecture (37:03–38:36) says that as intelligence rises the
extractable fraction of a network's knowledge tends to one — and that it is
"possible to architect it in such a way". The theorem shows the second clause is not
decoration. Fix a program c₀ (the network) and the predicate "c computes the same
function as c₀". Rice's theorem (ComputablePred.rice₂) says no computable predicate
decides it as soon as some program differs from c₀. So there is no uniform procedure
that takes an exported program and certifies that it matches the network
extensionally. Transparency cannot be verified after the fact by a general checker;
the certificate has to be part of the export — built in, architected.

THE DECIDABLE HALF (`FuelBoundedAgree`, `fuelBoundedAgree_refl`,
`eval_eq_of_forall_fuelBoundedAgree`, `fuelBoundedAgree_of_fuel_zero`). On a finite
input set with a fixed fuel budget, agreement of two programs is a finite
conjunction of equalities in Option ℕ, hence decidable — the Decidable instance is
inferred, not proved. This is the regime PhysProof's own capstone lives in:
PhysProof.it_from_bit (Foundations/ItFromBit/ItFromBit.lean) closes by pure-kernel
decide at about 10³ interpreter steps, and docs/AXIOM-LEDGER.md §3 measures the
kernel's practical ceiling at 10³–10⁶ steps. eval_eq_of_forall_fuelBoundedAgree
says the undecidable predicate is exactly the limit of the decidable ones: agreement
at every finite (S, k) is extensional equality, which is where Rice bites. And
fuelBoundedAgree_of_fuel_zero is the specification gap in miniature: with fuel 0 no
certificate certifies anything, so every pair of programs "agrees" — Dalrymple et
al.'s warning that "it is difficult to create such specifications without leaving a
substantial gap between what was specified and what was intended", as a theorem.

Two sibling results in this repository use the same Rice mechanism and are
cross-referenced by name only (this module imports nothing beyond
Mathlib.Computability.Halting): PhysProof.Cognition.cogarch_bisim_undecidable
(Foundations/Cognition/BisimUndecidable.lean) and PhysProof.spectral_gap_undecidable
(Targets/SpectralGapUndecidability.lean).

Honest scope. (1) Certificates here are fuel bounds for Mathlib's partial-recursive
codes, not proof objects in a logic. The asymmetry is stated in the cleanest setting
Mathlib certifies; the "300-line checker" is the lecture's analogy, and its formal
counterpart here is evaln, not a Lean kernel. Carneiro's Lean4Lean (arXiv:2403.14064)
is the reference for the kernel itself and is not formalized. (2) Nothing is proved
about the extractable fraction, about intelligence, or about the conjecture's truth;
the Rice theorem bears on its "architect" clause only. (3) Mathlib's evaln is
compiled by well-founded recursion, which the kernel does not unfold under decide;
the concrete FuelBoundedAgree instances in the inline tests therefore close by
rewriting with evaln's equation lemmas — still pure kernel, but not the decide path
it_from_bit uses for its structurally fuel-recursive Brainfuck interpreter.
(4) "Computable" bounds the cost of checking only as far as "primitive recursive";
that is the honest formal shadow of "linear time", not the thing itself.
-/

/- PLAIN
Finding a needle in a haystack and checking that the thing in your hand is a needle are not the same kind of job. This file proves that, for computer programs, they are not even the same kind of *possible*. Checking a claimed run — "this program, on this input, within this many steps, produces this answer" — is mechanical work any machine can do: the magnifying glass. Deciding whether such a run exists at all, for a program and input you are handed, is work no machine can do in general: the haystack has no bottom. And the two jobs concern literally the same question — a run exists exactly when the program halts — so it is one question with a cheap "yes, here it is" and no procedure for "no, there is none". The same wall stands in front of the lecture's dream of a fully transparent AI: no general checker can confirm that an exported explanation of a network computes what the network computes, so transparency has to be designed in — the certificate has to ship with the export. What *can* be done is the finite version: on a fixed list of inputs with a fixed step budget, agreement is decidable, and that finite regime is exactly where this repository's own kernel-checked capstone lives.
confidence: 84
breaks: the "needle" here is a step-bounded run of a partial-recursive code, not a proof in a logic, and the "magnifying glass" is Mathlib's evaln, not a 300-line proof checker — the analogy carries the asymmetry but not the size claim; and "no procedure" means no computable predicate, which says nothing about how hard the finite, decidable cases are in practice.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <g stroke="var(--amber)">
    <path d="M6 66 L14 44"/>
    <path d="M10 68 L24 40"/>
    <path d="M16 70 L18 46"/>
    <path d="M22 70 L34 46"/>
    <path d="M28 68 L20 50"/>
    <path d="M32 70 L40 52"/>
    <path d="M8 60 L30 58"/>
    <path d="M12 52 L36 62"/>
    <path d="M4 70 L44 70"/>
  </g>
  <line x1="26" y1="60" x2="30" y2="50" stroke="var(--green)" stroke-width="2"/>
  <text x="18" y="30" font-size="12" fill="var(--red)" stroke="none">?</text>
  <circle cx="58" cy="30" r="12" stroke="var(--text2)" stroke-width="2"/>
  <line x1="66.5" y1="38.5" x2="76" y2="48" stroke="var(--text2)" stroke-width="3"/>
  <line x1="52" y1="36" x2="64" y2="24" stroke="var(--green)" stroke-width="2.2"/>
  <circle cx="63.5" cy="24.5" r="1.2" fill="var(--green)" stroke="var(--green)"/>
  <text x="49" y="66" font-size="7" fill="var(--text3)" stroke="none">check</text>
  <text x="6" y="12" font-size="7" fill="var(--text3)" stroke="none">search</text>
</svg>
-/

/- REFERENCES
PAPER: Tegmark & Omohundro, "Provably safe systems: the only path to controllable AGI", arXiv:2309.01933 (2023)
  url: https://arxiv.org/abs/2309.01933
  doi: 10.48550/arXiv.2309.01933
  "§3: MetaMath's verifier 'is only 300 lines of Python, runs in linear time'. §5: 'it can be notoriously difficult to find proofs, they are fast and simple to verify'. The asymmetry this module proves in Mathlib's setting: `certificate_check_computable` vs `certificate_search_uncomputable`."

PAPER: Dalrymple, Skalse, Bengio, Russell, Tegmark, Seshia, Omohundro, Szegedy, Goldhaber, Ammann, Abate, Halpern, Barrett, Zhao, Zhi-Xuan, Wing, Tenenbaum, "Towards Guaranteed Safe AI: A Framework for Ensuring Robust and Reliable AI Systems", arXiv:2405.06624 (2024)
  url: https://arxiv.org/abs/2405.06624
  doi: 10.48550/arXiv.2405.06624
  "The needle-in-a-haystack framing; a verifier of 'a few hundred lines'; and the warning that 'it is difficult to create such specifications without leaving a substantial gap between what was specified and what was intended' — `fuelBoundedAgree_of_fuel_zero` is that gap at its most literal."

PAPER: Turing, "On computable numbers, with an application to the Entscheidungsproblem", Proc. London Math. Soc. s2-42, 230–265 (1936)
  url: https://doi.org/10.1112/plms/s2-42.1.230
  doi: 10.1112/plms/s2-42.1.230
  "The halting problem, here as Mathlib's `ComputablePred.halting_problem`."

PAPER: Church, "An unsolvable problem of elementary number theory", Am. J. Math. 58, 345–363 (1936)
  url: https://doi.org/10.2307/2371045
  doi: 10.2307/2371045
  "The independent undecidability result; the Church–Turing pair is the floor under `certificate_search_uncomputable`."

PAPER: Rice, "Classes of recursively enumerable sets and their decision problems", Trans. Amer. Math. Soc. 74, 358–366 (1953)
  url: https://doi.org/10.1090/S0002-9947-1953-0053041-6
  doi: 10.1090/S0002-9947-1953-0053041-6
  "Every non-trivial extensional property of programs is undecidable; Mathlib's `ComputablePred.rice₂` is the form used by `export_equivalence_undecidable`."

PAPER: Gödel, letter to von Neumann, 20 March 1956; in Gödel, Collected Works, vol. V (Oxford, 2003)
  "Asks how fast the number of steps needed to decide whether a formula has a proof of length n grows with n — the quantitative form of the needle/haystack asymmetry, before P vs NP was named. Not formalized; the undecidable case here is its absolute limit."

PAPER: Carneiro, "Lean4Lean: Towards a formalized metatheory for the Lean theorem prover", arXiv:2403.14064 (2024)
  url: https://arxiv.org/abs/2403.14064
  doi: 10.48550/arXiv.2403.14064
  "The reference for the checker that actually verifies this file. The formal counterpart of the '300-line checker' in this module is Mathlib's `evaln`, not the Lean kernel; Lean4Lean is where the kernel's own trust is being pinned down."

PAPER: Tegmark, "Neural network interpretability: symmetry, geometry and formal verification", IPAM lecture, recorded 2026-09-01 (YouTube nRrt7AczYV4)
  url: https://www.youtube.com/watch?v=nRrt7AczYV4
  "42:14–43:15: 'discovering a proof … is a search problem … much harder to find a needle in a haystack than to verify that it's a needle … the only thing you have to understand is the statement of the theorem or the spec and the 300 line little proof checker'. 37:03–38:36: the Asymptotic Internal Transparency Conjecture — as intelligence rises the extractable fraction → 1, 'possible to architect it in such a way'."
-/

import Mathlib.Computability.Halting
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

/-!
# PhysProof.Foundations.Interpretability.VerificationAsymmetry

The needle and the haystack: checking a certificate is computable, searching
for one is not, and both statements are about the same predicate. Companion
paper: *The Extractable Fraction, Compiled* (`Papers/extractable-fraction/`),
on Tegmark's IPAM 2026 lecture.

Setting: Mathlib's partial-recursive codes `Nat.Partrec.Code`, with `eval`
the (partial) semantics and `evaln k` the step-bounded evaluator with fuel `k`.

## Main definitions

- `FuelBoundedAgree S k c c'` : `∀ n ∈ S, evaln k c n = evaln k c' n` — decidable

## Main results

| Theorem | Reading |
|---|---|
| `certificate_check_computable` | `(k, c, n) ↦ evaln k c n` is computable: checking a certificate is cheap |
| `certificate_search_uncomputable` | `c ↦ (eval c n).Dom` is not a computable predicate: no search procedure |
| `certificate_iff_halts` | `(eval c n).Dom ↔ ∃ k x, x ∈ evaln k c n`: the two theorems share their object |
| `export_equivalence_undecidable` | Rice: `c ↦ (eval c = eval c₀)` is undecidable once some program differs from `c₀` |
| `fuelBoundedAgree_refl` | the decidable half is inhabited |
| `eval_eq_of_forall_fuelBoundedAgree` | agreement at every finite budget is extensional equality |
| `fuelBoundedAgree_of_fuel_zero` | at fuel `0` every pair agrees: the specification gap |
| `verification_asymmetry` | the packaged pair (check computable) ∧ (search uncomputable, ∀ n) |

## What is not claimed

Nothing about the extractable fraction, about intelligence, or about the
truth of the Asymptotic Internal Transparency Conjecture. Rice's theorem
bears on the conjecture's "architect" clause: self-export cannot be
self-verified by a uniform procedure, so transparency has to be built in.
-/

namespace PhysProof.Interpretability

/-! ## The checker: computable -/

/-- **Checking a certificate is computable.** A certificate that code `c`
    halts on input `n` is a fuel bound `k` together with the value
    `evaln k c n` produces; the map `((k, c), n) ↦ evaln k c n` is primitive
    recursive (`Nat.Partrec.Code.primrec_evaln`), hence computable. This is
    the checker's half of the trusted base — Tegmark & Omohundro's
    "300 lines of Python, runs in linear time" (arXiv:2309.01933 §3), in the
    setting where Mathlib certifies it. -/
theorem certificate_check_computable :
    Computable (fun p : (ℕ × Nat.Partrec.Code) × ℕ => Nat.Partrec.Code.evaln p.1.1 p.1.2 p.2) :=
  Nat.Partrec.Code.primrec_evaln.to_comp

/-! ## The search: uncomputable -/

/-- **Searching for a certificate is uncomputable.** Whether ANY certificate
    exists for `c` on input `n` — whether `eval c n` halts — is the halting
    problem (Turing 1936, Church 1936): for every fixed `n`, no computable
    predicate decides `c ↦ (eval c n).Dom` (`ComputablePred.halting_problem`).
    This is the haystack: Tegmark's "much harder to find a needle in a
    haystack than to verify that it's a needle" (IPAM 2026, 42:14–43:15),
    in its absolute form. -/
theorem certificate_search_uncomputable (n : ℕ) :
    ¬ ComputablePred (fun c : Nat.Partrec.Code => (Nat.Partrec.Code.eval c n).Dom) :=
  ComputablePred.halting_problem n

/-- **The two theorems are about the same object.** `eval c n` halts iff some
    fuel `k` and value `x` certify it, `x ∈ evaln k c n` — soundness
    (`evaln_sound`) and completeness (`evaln_complete`) of the step-bounded
    evaluator. So the predicate whose instances `certificate_check_computable`
    checks cheaply is exactly the predicate `certificate_search_uncomputable`
    says no procedure decides. -/
theorem certificate_iff_halts (c : Nat.Partrec.Code) (n : ℕ) :
    (Nat.Partrec.Code.eval c n).Dom ↔ ∃ k x, x ∈ Nat.Partrec.Code.evaln k c n := by
  constructor
  · intro hd
    obtain ⟨x, hx⟩ := Part.dom_iff_mem.mp hd
    obtain ⟨k, hk⟩ := Nat.Partrec.Code.evaln_complete.mp hx
    exact ⟨k, x, hk⟩
  · rintro ⟨k, x, hx⟩
    exact Part.dom_iff_mem.mpr ⟨x, Nat.Partrec.Code.evaln_sound hx⟩

/-! ## Rice's theorem for self-export -/

/-- **Export equivalence is undecidable.** Fix a program `c₀` (the network).
    Whether an exported program `c` computes the same function as `c₀` is an
    extensional property of `c`, so by Rice's theorem (Rice 1953;
    `ComputablePred.rice₂`) it is undecidable as soon as it is non-trivial —
    as soon as some program differs from `c₀`. No uniform procedure takes an
    export and certifies that it matches the network.

    This is why the "architect" clause of Tegmark's Asymptotic Internal
    Transparency Conjecture (IPAM 2026, 37:03–38:36: an extractable fraction
    → 1 is "possible to architect it in such a way") is load-bearing:
    transparency cannot be verified after the fact by a general checker; the
    certificate has to be part of the export. -/
theorem export_equivalence_undecidable (c₀ : Nat.Partrec.Code)
    (hne : ∃ c, Nat.Partrec.Code.eval c ≠ Nat.Partrec.Code.eval c₀) :
    ¬ ComputablePred (fun c : Nat.Partrec.Code =>
        Nat.Partrec.Code.eval c = Nat.Partrec.Code.eval c₀) := by
  intro hC
  have H : ∀ cf cg, Nat.Partrec.Code.eval cf = Nat.Partrec.Code.eval cg →
      (cf ∈ {c | Nat.Partrec.Code.eval c = Nat.Partrec.Code.eval c₀} ↔
        cg ∈ {c | Nat.Partrec.Code.eval c = Nat.Partrec.Code.eval c₀}) := by
    intro cf cg hfg
    simp only [Set.mem_setOf_eq, hfg]
  rcases (ComputablePred.rice₂ _ H).mp hC with h | h
  · have h0 : c₀ ∈ {c | Nat.Partrec.Code.eval c = Nat.Partrec.Code.eval c₀} := by simp
    rw [h] at h0
    simp at h0
  · obtain ⟨c, hc⟩ := hne
    apply hc
    have h1 : c ∈ {c | Nat.Partrec.Code.eval c = Nat.Partrec.Code.eval c₀} := by
      rw [h]; exact Set.mem_univ c
    exact h1

/-! ## The decidable half -/

/-- **Fuel-bounded agreement on a finite input set.** Two codes `c`, `c'`
    agree on every input `n ∈ S` within fuel `k`. This is the finite,
    decidable shadow of extensional equality: a finite conjunction of
    equalities in `Option ℕ`, so its `Decidable` instance is inferred
    (`instDecidableFuelBoundedAgree`). On a finite input set with a fixed
    fuel budget, agreement can be checked — which is exactly why
    `PhysProof.it_from_bit` (`Foundations/ItFromBit/ItFromBit.lean`) closes
    by pure-kernel `decide` at about `10³` interpreter steps, and why
    `docs/AXIOM-LEDGER.md` §3 measures the kernel's practical ceiling at
    `10³`–`10⁶` steps. -/
def FuelBoundedAgree (S : Finset ℕ) (k : ℕ) (c c' : Nat.Partrec.Code) : Prop :=
  ∀ n ∈ S, Nat.Partrec.Code.evaln k c n = Nat.Partrec.Code.evaln k c' n

/-- Agreement on a finite set within a fixed fuel budget is decidable: a
    `Finset`-bounded `∀` over a `DecidableEq` on `Option ℕ`. (Decidability
    is data, so it is an instance, not a theorem.) Note that Mathlib's
    `evaln` is compiled by well-founded recursion, which the kernel does not
    unfold under `decide`; concrete instances close by `evaln`'s equation
    lemmas instead — see the inline tests. -/
instance instDecidableFuelBoundedAgree (S : Finset ℕ) (k : ℕ) (c c' : Nat.Partrec.Code) :
    Decidable (FuelBoundedAgree S k c c') := by
  unfold FuelBoundedAgree; infer_instance

/-- The decidable half is inhabited: every code agrees with itself on every
    finite set at every budget. -/
theorem fuelBoundedAgree_refl (S : Finset ℕ) (k : ℕ) (c : Nat.Partrec.Code) :
    FuelBoundedAgree S k c c :=
  fun _ _ => rfl

/-- **The specification gap in miniature.** With fuel `0` the step-bounded
    evaluator certifies nothing (`evaln 0 c n = none` for every `c`, `n`), so
    every pair of codes agrees on every input set. A finite-fuel
    specification can be satisfied vacuously — Dalrymple et al.'s
    "substantial gap between what was specified and what was intended"
    (arXiv:2405.06624), as a theorem. -/
theorem fuelBoundedAgree_of_fuel_zero (S : Finset ℕ) (c c' : Nat.Partrec.Code) :
    FuelBoundedAgree S 0 c c' := by
  intro n _
  simp [Nat.Partrec.Code.evaln]

/-- **The undecidable predicate is the limit of the decidable ones.** If two
    codes agree on every finite input set at every fuel budget, they compute
    the same partial function (`evaln_complete` in both directions). So
    `export_equivalence_undecidable` is precisely the statement that the
    passage from "every finite `(S, k)`" to "all of them" cannot be
    mechanized — each finite check is decidable; the conjunction of all of
    them is not. -/
theorem eval_eq_of_forall_fuelBoundedAgree (c c' : Nat.Partrec.Code)
    (h : ∀ (S : Finset ℕ) (k : ℕ), FuelBoundedAgree S k c c') :
    Nat.Partrec.Code.eval c = Nat.Partrec.Code.eval c' := by
  funext n
  have hk : ∀ k, Nat.Partrec.Code.evaln k c n = Nat.Partrec.Code.evaln k c' n :=
    fun k => h {n} k n (Finset.mem_singleton_self n)
  ext x
  rw [Nat.Partrec.Code.evaln_complete, Nat.Partrec.Code.evaln_complete]
  simp only [hk]

/-! ## The packaged asymmetry -/

/-- **The verification asymmetry.** Checking a step-bounded certificate is
    computable; deciding whether one exists is not, for every input. Both
    conjuncts are about the predicate `certificate_iff_halts` identifies. -/
theorem verification_asymmetry :
    Computable (fun p : (ℕ × Nat.Partrec.Code) × ℕ => Nat.Partrec.Code.evaln p.1.1 p.1.2 p.2) ∧
    ∀ n, ¬ ComputablePred (fun c : Nat.Partrec.Code => (Nat.Partrec.Code.eval c n).Dom) :=
  ⟨certificate_check_computable, certificate_search_uncomputable⟩

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (certificate_check_computable)
#check (certificate_search_uncomputable)
#check (certificate_iff_halts)
#check (export_equivalence_undecidable)
#check (verification_asymmetry)

/-- A needle: the code `zero` halts on input `0`, certified with fuel `1`
    and value `0` — `evaln 1 zero 0 = some 0`. -/
example : (Nat.Partrec.Code.eval Nat.Partrec.Code.zero 0).Dom :=
  (certificate_iff_halts _ _).mpr ⟨1, 0, by simp [Nat.Partrec.Code.evaln]⟩

/-- The same fact by definitional unfolding: `eval zero 0 = pure 0`. -/
example : (Nat.Partrec.Code.eval Nat.Partrec.Code.zero 0).Dom := trivial

/-- Fuel `0` certifies nothing. -/
example : Nat.Partrec.Code.evaln 0 Nat.Partrec.Code.zero 0 = none := by
  simp [Nat.Partrec.Code.evaln]

/-- The decidable half, reflexively. -/
example : FuelBoundedAgree {0, 1, 2} 3 Nat.Partrec.Code.zero Nat.Partrec.Code.zero :=
  fuelBoundedAgree_refl _ _ _

/-- A non-trivial positive instance: `zero` and `zero ∘ zero` agree on
    `{0, 1, 2}` within fuel `3`. Closed by `evaln`'s equation lemmas (the
    kernel does not unfold the well-founded `evaln` under `decide`). -/
example : FuelBoundedAgree {0, 1, 2} 3 Nat.Partrec.Code.zero
    (Nat.Partrec.Code.comp Nat.Partrec.Code.zero Nat.Partrec.Code.zero) := by
  intro n hn
  simp only [Finset.mem_insert, Finset.mem_singleton] at hn
  rcases hn with rfl | rfl | rfl <;> simp [Nat.Partrec.Code.evaln]

/-- Negative control: `zero` and `succ` already disagree at input `0`
    within fuel `3` (`some 0 ≠ some 1`). -/
example : ¬ FuelBoundedAgree {0, 1, 2} 3 Nat.Partrec.Code.zero Nat.Partrec.Code.succ := by
  intro h
  have h0 := h 0 (by simp)
  simp [Nat.Partrec.Code.evaln] at h0

/-- Rice's hypothesis is satisfiable: `succ` and `zero` compute different
    functions (`eval succ 0 = some 1`, `eval zero 0 = some 0`), so export
    equivalence to `zero` is undecidable. -/
example : ¬ ComputablePred (fun c : Nat.Partrec.Code =>
    Nat.Partrec.Code.eval c = Nat.Partrec.Code.eval Nat.Partrec.Code.zero) :=
  export_equivalence_undecidable Nat.Partrec.Code.zero ⟨Nat.Partrec.Code.succ, by
    intro h
    have h0 : Part.some (1 : ℕ) = Part.some 0 := congrFun h 0
    exact one_ne_zero (Part.some_inj.mp h0)⟩

end PhysProof.Interpretability

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof.Interpretability
assert_no_sorry certificate_check_computable
assert_no_sorry certificate_search_uncomputable
assert_no_sorry certificate_iff_halts
assert_no_sorry export_equivalence_undecidable
assert_no_sorry fuelBoundedAgree_refl
assert_no_sorry fuelBoundedAgree_of_fuel_zero
assert_no_sorry eval_eq_of_forall_fuelBoundedAgree
assert_no_sorry verification_asymmetry
assert_pure_kernel certificate_check_computable
assert_pure_kernel certificate_search_uncomputable
assert_pure_kernel certificate_iff_halts
assert_pure_kernel export_equivalence_undecidable
assert_pure_kernel fuelBoundedAgree_refl
assert_pure_kernel fuelBoundedAgree_of_fuel_zero
assert_pure_kernel eval_eq_of_forall_fuelBoundedAgree
assert_pure_kernel verification_asymmetry
end PhysProof.Interpretability
-- ============================================================
