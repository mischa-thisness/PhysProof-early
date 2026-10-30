/- @dashboard
id: kolmogorov_uncomputable
label: Least-Index Complexity Is Uncomputable (Code numbering)
phase: 10
difficulty: medium
blocks:
blockedBy: kolmogorov_complexity
witness_level: intended
domain: information_theory
desc: One result family, for ONE concrete machine — Mathlib's numbering of Nat.Partrec.Code run on input 0, with the INDEX as the program. The numbering is not shown to be an additively optimal universal machine, so this is the least-index complexity of one numbering, not Kolmogorov complexity up to an additive constant. Headline theorems: no_computable_unbounded_lower_bound, no_computable_finder_up_to_additive_bits, K_not_computable_of_simulates. Four parts. (A) UNCOMPUTABLE — Kc x is the least index of a program printing x; no_computable_unbounded_lower_bound is the Berry / Kleene argument (Kleene's second recursion theorem, Nat.Partrec.Code.fixed_point₂), proved once; Kc_not_computable and bitLen_Kc_not_computable are instances with Computable in the type; no_computable_finder_up_to_computable_slack and no_computable_finder_up_to_additive_bits: no computable procedure returns, for every datum, a program within any computable slack of the least index, in particular within k bits of the minimum bit length; a finder without minimality IS computable (computable_finder_exists). (B) APPROXIMABLE FROM ABOVE, NO COMPUTABLE STOPPING RULE — KcFuel t x, the least index printing x with evaln fuel t, capped by the constant-code index (fuel, not a step count: fuel_one_prints_everything), is primitive recursive (KcFuel_primrec), non-increasing in the fuel and eventually equal to Kc (KcFuel_eventually_eq), so Kc is upper semicomputable (Kc_upperSemicomputable; the definition is not satisfied by every function: halting_indicator_not_upperSemicomputable); generic_modulus_iff_computable: for any computable non-increasing approximation of any f, a computable modulus exists iff permanence is decidable iff f is computable; its instances no_computable_boredom_time_any_observer, permanent_not_re, no_computable_patience, plateau_before_progress and late_interest are the uncomputability of Kc restated, not further results; the positive companions not_permanent_re (the negation is r.e.) and permanent_decidable_per_datum are elementary and do not use it. (C) THE FUEL-CHARGED COST IS COMPUTABLE — fuelCost t x = bitLen (KcFuel t x) + bitLen t; KT is DEFINED as a bounded search, so KT_computable holds by construction and the content is KT_le (a fuel whose own bit length exceeds the cost at fuel 0 cannot win, so the bounded search loses nothing); KT_isLeast: KT x is the least element of the set of costs over ALL fuels; min_fuelCost_computable states the result without the definition. (D) THE IN-TREE K — K_not_computable_of_simulates: every in-tree UniversalInterpreter that computably simulates Code under an injective data coding has uncomputable kolmogorovComplexity (stated on ℕ through the coding, because the tree has no Primcodable (List UInt8) instance); general_interpreter_mutant_false: for an arbitrary in-tree UniversalInterpreter the claim is FALSE (the structure has no universality field); K_codeInterp_off_image: the in-tree K of the bridged interpreter is 0 off the unary image. Textbook mathematics, new to this tree, not first in Lean.
relevance: Schmidhuber's 2009 paper says in its Introduction that "there is no general way of finding the shortest program computing any given data" and lists "(2) a computable measure of the compressor's progress" among the crucial ingredients of its framework. Part A compiles the first of these two sentences, with Computable in the type, for one numbering; the in-tree K_not_computable (Foundations/AlgorithmicInfo/KolmogorovComplexity.lean) has no computability notion in its statement and its docstring names the full theorem an open target. Parts B and C bracket the second sentence: the uncharged ideal is approachable from above but has no computable stopping rule, and the long version's own resource charge (eq. (4), here with evaln fuel in place of running time) makes the cost computable.
diffRationale: Medium. One genuine argument — Kleene's second recursion theorem (Nat.Partrec.Code.fixed_point₂) plus pigeonhole on an injective function — is used once; every uncomputability and undecidability statement about Kc, KcFuel and the in-tree kolmogorovComplexity is derived from it (a least-search turns a slack bound into an unbounded lower bound; a generic limit lemma turns uncomputability into no computable modulus and undecidable permanence). The positive half is Primrec bookkeeping (primrec_evaln, Primrec.list_findIdx) with evaln_mono and evaln_complete; Part C is a bounded search; the two counter-models are short (idInterp; the halting indicator, which uses Mathlib's ComputablePred.halting_problem_not_re as a black box). Zero sorrys, zero axioms, every theorem assert_pure_kernel-guarded.
ref: Schmidhuber, "Simple Algorithmic Theory of Subjective Beauty, Novelty, Surprise, Interestingness, Attention, Curiosity, Creativity, Art, Science, Music, Jokes", Journal of the Society of Instrument and Control Engineers 48(1):21-32 (2009), doi:10.11499/sicejl.48.21, Sections 1 and 6; long version "Driven by Compression Progress", arXiv:0812.4360, Appendix A.3-A.4, eqs. (3)-(4); Li & Vitányi, An Introduction to Kolmogorov Complexity and its Applications (2nd edition), Springer (1997), the paper's ref. 25 (not consulted at source)
url: https://doi.org/10.11499/sicejl.48.21
links:
  - Schmidhuber 2009, Simple Algorithmic Theory of Subjective Beauty ... (J. SICE 48(1):21-32) | https://doi.org/10.11499/sicejl.48.21 | paper
  - Schmidhuber, Driven by Compression Progress (long version, arXiv:0812.4360) | https://arxiv.org/abs/0812.4360 | paper
  - Li & Vitányi, An Introduction to Kolmogorov Complexity and its Applications (2nd ed., 1997; the paper's ref. 25, bibliographic record only, not consulted at source) | https://doi.org/10.1007/978-1-4757-2606-0 | book
  - Mathlib: Computability.PartrecCode (Code, evaln, fixed_point₂) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Computability/PartrecCode.html | mathlib
  - Mathlib: Computability.Halting | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Computability/Halting.html | mathlib
  - Kolmogorov complexity (Wikipedia) | https://en.wikipedia.org/wiki/Kolmogorov_complexity | wiki
-/

/- NARRATIVE
The Introduction of Schmidhuber's 2009 paper states one fact of computability
theory: "Unfortunately there is no general way of finding the shortest program
computing any given data" (Section 1; lines 41-43 of the text conversion of the
paper used in the 2026-10-05 scoping pass, where the sentence carries the
paper's refs 23, 25, 70 and 71). Its closing section names, among the "crucial
ingredients of the corresponding formal framework", "(2) a computable measure
of the compressor's progress (to calculate intrinsic rewards)" (Section 6;
text lines 465-473, left column). This module compiles the mathematics behind
those two sentences for one concrete machine, and says exactly which machine.

THE MACHINE. Programs are Mathlib's partial recursive codes
(`Nat.Partrec.Code`) run on input 0. A program IS its index in Mathlib's
numbering of codes, and `Kc x` is the least index of a program that prints `x`.
Sizes are indices throughout; bits appear only where `bitLen`, ⌊log₂ (p + 1)⌋,
is literally applied. The resource in Parts B and C is the first argument of
Mathlib's `evaln`, which is fuel: it bounds the size of every input a
sub-program is run on and the depth of `prec` / `rfind'` unfolding, while
`pair` and `comp` recurse at the same fuel (read off the definition of `evaln`
in Mathlib's `Computability/PartrecCode.lean`). With fuel 1 every datum
already has a program that prints it (`fuel_one_prints_everything`), so fuel
is not a count of steps. The numbering is NOT shown to be an additively optimal
universal machine. The result is therefore "the least-index complexity of one
concrete numbering is uncomputable", not a statement about Kolmogorov
complexity up to an additive constant.

PART A, UNCOMPUTABLE (`no_computable_unbounded_lower_bound`,
`Kc_not_computable`, `bitLen_Kc_not_computable`,
`no_computable_finder_up_to_computable_slack`,
`no_computable_finder_up_to_additive_bits`). The Berry / Kleene argument is
proved once: a computable lower bound on `Kc` cannot be unbounded, because by
Kleene's second recursion theorem (`Nat.Partrec.Code.fixed_point₂`) some code
searches for the first datum whose bound exceeds the code's own index and
prints it. `Kc_not_computable` and the bit-length form are instances, with
`Computable` in the type. A least-search turns any computable slack into such
a lower bound (`no_computable_injection_below_slack`), which gives the finder
forms: no computable procedure returns, for every datum, a program within any
computable slack of the least index, and in particular none comes within k
bits of the minimum bit length, for any constant k. A finder without
minimality is computable (`computable_finder_exists`), and each hypothesis of
the general theorem is shown necessary by an example.

PART B, APPROXIMABLE FROM ABOVE WITH NO COMPUTABLE STOPPING RULE
(`KcFuel_primrec`, `KcFuel_eventually_eq`, `Kc_upperSemicomputable`,
`generic_modulus_iff_computable`, `no_computable_boredom_time_any_observer`,
`permanent_not_re`, `not_permanent_re`, `no_computable_patience`,
`plateau_before_progress`, `late_interest`). `KcFuel t x`, the least index that
prints `x` with fuel `t` (capped by the constant code), is primitive recursive,
non-increasing in the fuel and eventually equal to `Kc`; so `Kc` is upper
semicomputable (a definition that not every function satisfies:
`halting_indicator_not_upperSemicomputable`). The generic limit lemma then
says, for any computable non-increasing approximation of any function f: a
computable modulus exists if and only if "no further change, ever" is
decidable, if and only if f is computable. Applied to `Kc`: no observer whose
computable index sequence converges to `Kc` has a computable bound on the
stage of its last change; for the fuel-bounded search, permanence is not even
recursively enumerable uniformly in (fuel, datum), while its negation is, and
for each single datum it is decidable (`permanent_decidable_per_datum`); no
computable waiting rule certifies permanence; zero interest now does not
exclude progress later; and progress occurs at arbitrarily late fuel. The
negative statements here are ONE result, the uncomputability of `Kc` pushed
through the generic lemma, and they are counted once with Part A; the two
positive ones (the r.e. negation, the per-datum decider) are elementary.

PART C, THE FUEL-CHARGED COST IS COMPUTABLE (`KT_le`, `KT_isLeast`,
`min_fuelCost_computable`, `KT_computable`). The long version of the paper
(arXiv:0812.4360, Appendix A.4, eq. (4)) charges a program its length plus the
logarithm of its running time, and (Appendix A.7) assumes a compressor that
"is not super-complex such as Kolmogorov's". With `evaln` fuel standing in for
running time, `fuelCost t x` is the bit length of the best index found with
fuel `t` plus the bit length of `t`. `KT` is DEFINED as the minimum of this
cost over fuels up to a computable horizon, so `KT_computable` holds by
construction; the content is `KT_le`: a fuel whose own bit length exceeds the
cost at fuel 0 can never win, so the bounded search loses nothing and `KT x`
is the least cost over ALL fuels (`KT_isLeast`). `min_fuelCost_computable`
states the result without the definition: some computable function returns,
for every datum, the least fuel-charged cost. The charged minimum is
computable; the uncharged limit `Kc` is not
(`fuel_aware_computable_limit_not`).

PART D, THE IN-TREE K (`K_not_computable_of_simulates`,
`kolmogorovComplexity_codeInterp_not_computable`,
`general_interpreter_mutant_false`, `K_codeInterp_off_image`). Any in-tree
`UniversalInterpreter` that computably simulates `Code` under an injective data
coding has an uncomputable `kolmogorovComplexity`; `codeInterp` is an instance.
The statement is on ℕ → ℕ through the coding because the tree has no
`Primcodable (List UInt8)` instance (instance synthesis fails, checked on
2026-10-05), so `Computable` cannot be stated on byte strings directly.
Two warnings are kernel-checked. For an arbitrary in-tree
`UniversalInterpreter` the claim is false: the structure has no universality
field, and `idInterp`, which prints its own index, has a computable complexity.
And the in-tree K of `codeInterp` is 0 on every byte string outside the unary
image. The existing in-tree theorem `K_not_computable`
(`KolmogorovComplexity.lean`, near line 320) is left untouched; it has no
`Computable` in its type.

ATTRIBUTION. Textbook mathematics, new to this tree. The uncomputability of
shortest descriptions is usually credited to Kolmogorov and to Chaitin (not
consulted at source). For its sentence the paper cites Kolmogorov (its
ref. 23), Li and Vitányi's textbook (ref. 25) and Solomonoff (refs 70 and 71,
the latter printed there with the year 1978); none of the four was consulted
at source, so no theorem or section number is given, and ref. 71 is named
without a record. Approximation from above without a computable modulus is
standard and usually attributed to Zvonkin and Levin (not consulted at
source). The generic limit lemma is folklore. The computability of a
time-charged complexity is the classical fact about Levin's Kt (not consulted
at source). Machine-checked proofs of the uncomputability of Kolmogorov
complexity are reported in other systems: in HOL4, Catt and Norrish, "On
the Formalisation of Kolmogorov Complexity" (CPP; abstract page fetched
during scoping, proof source not consulted at source); in Coq, Forster, Kunze
and Lauermann, "Synthetic Kolmogorov Complexity in Coq" (ITP; abstract
page fetched during scoping, proof source not consulted at source); and in
Lean 4 a package listed on Reservoir, AlexeyMilovanov/kolmogorov_complexity,
which lists uncomputability results for natural-number complexity (listing
page fetched during scoping; repository source not inspected, statements not
compared). This module is therefore not the first formalisation, and not the
first in Lean.

WHAT IS NOT CLAIMED. Not Kolmogorov complexity for an optimal universal
machine: one numbering, the index as the program, additive optimality neither
proved nor checked. Not a step count: the resource is `evaln` fuel. Not Levin's
Kt: `KT` charges fuel, charges the fallback constant code zero fuel bits (a
fallback-free version was not compiled), and its non-degeneracy is
kernel-checked at one datum only (`KT_one_lt_fuelCost_zero`); for an infinite
family it was argued on paper only during scoping and is not claimed here. Not
a theorem about the paper's adaptive, resource-limited compressor: Part B
covers observers that converge to `Kc`, the paper nowhere asserts that boredom
is undecidable, and `plateau_before_progress` is a limit of this model's
reading, not a fault of the paper. Not a byte-string theorem: Part D is
stated on ℕ through an injective coding, and for `codeInterp` it sees unary
strings only. Not several theorems: one result family. No fault of the paper
is claimed; its sentence is correct, and this module compiles it for one
concrete numbering.
-/

/- PLAIN
Picture a catalogue that lists every recipe ever written, numbered 0, 1, 2 and
so on. For any dish you may ask: which is the first recipe in the catalogue
that produces exactly this dish? An answer always exists, because somewhere
there is the silly recipe that just says "serve this very dish". Yet no
procedure a cook could follow finds that first recipe for every dish, and none
even gets within a fixed number of digits of its catalogue number. The reason
is a recipe that talks about itself: "find the first dish whose earliest recipe
comes later in the catalogue than this recipe, and cook it" would be an early
recipe for a dish that was promised to have none. What you can do is run a
test kitchen: give every recipe one hour, then two, then three, and keep a note
of the earliest recipe that has delivered so far. The note only ever improves,
and one day it is right. But no rule tells you that the day has come: however
long the note has stayed the same, a better recipe may still come out of the
oven later. And if you start charging for the kitchen as well, so that a recipe
costs the length of its catalogue number plus the length of the booking, the
best price can be worked out by a finite search, because a booking that is long
enough costs too much to be the best deal.
confidence: 74
breaks: "kitchen hours" are evaln fuel, a bound on the size of the inputs a sub-recipe is run on and on the depth of prec / rfind' unfolding, not minutes of work — with fuel 1 every dish already has a recipe that delivers it; "no rule" means no single computable rule for all dishes at once, whereas for each single dish the day it comes right is a fixed fact; the catalogue is one particular numbering, not shown to be the most economical one, so the "first recipe" is a least index and not Kolmogorov complexity up to a constant; the silly fallback recipe is charged no kitchen time; and "this recipe" hides Kleene's recursion theorem, which is the real mathematics that makes the self-reference legitimate.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="10" y1="8" x2="10" y2="70" stroke="var(--text3)"/>
  <line x1="10" y1="70" x2="74" y2="70" stroke="var(--text3)"/>
  <path d="M12 14 H22 V27 H36 V40 H50 V52 H72" stroke="var(--text2)" stroke-width="2"/>
  <line x1="10" y1="52" x2="74" y2="52" stroke="var(--green)" stroke-dasharray="2 3"/>
  <circle cx="50" cy="52" r="2.6" fill="var(--green)" stroke="var(--green)"/>
  <line x1="62" y1="56" x2="62" y2="68" stroke="var(--amber)" stroke-dasharray="1.5 2.5"/>
  <text x="65" y="65" font-size="9" fill="var(--amber)" stroke="none">?</text>
  <circle cx="26" cy="59" r="5" stroke="var(--red)"/>
  <line x1="22.6" y1="55.6" x2="29.4" y2="62.4" stroke="var(--red)"/>
  <text x="14" y="10" font-size="6" fill="var(--text3)" stroke="none">index</text>
  <text x="60" y="78" font-size="6" fill="var(--text3)" stroke="none">fuel</text>
</svg>
-/

/- REFERENCES
PAPER: Schmidhuber, "Simple Algorithmic Theory of Subjective Beauty, Novelty, Surprise, Interestingness, Attention, Curiosity, Creativity, Art, Science, Music, Jokes", Journal of the Society of Instrument and Control Engineers 48(1):21-32 (2009)
  url: https://doi.org/10.11499/sicejl.48.21
  doi: 10.11499/sicejl.48.21
  "Section 1: 'Unfortunately there is no general way of finding the shortest program computing any given data' — `no_computable_finder_up_to_computable_slack`, `no_computable_finder_up_to_additive_bits`, `Kc_not_computable`, for one concrete numbering. Section 6: '(2) a computable measure of the compressor's progress' — Parts B and C."

PAPER: Schmidhuber, "Driven by Compression Progress", arXiv:0812.4360v2 (2009)
  url: https://arxiv.org/abs/0812.4360
  doi: 10.1007/978-3-642-02565-5_4
  "The long version, read in arXiv v2; published in Anticipatory Behavior in Adaptive Learning Systems, LNCS (LNAI) vol. 5499, pp. 48-76, Springer Berlin/Heidelberg 2009, printed version not read. Appendix A.3, eq. (3): C_l(p, h(≤ t)) = l(p), whose 'ultimate limit' is 'the length of the shortest program (for the given hardware)'. Appendix A.4, eq. (4): C_lτ(p, h(≤ t)) = l(p) + log τ(p, h(≤ t)) — `fuelCost`, `KT`, with evaln fuel in place of the running time τ."

PAPER: Li, Vitányi, "An Introduction to Kolmogorov Complexity and its Applications (2nd edition)", Springer New York (1997)
  url: https://doi.org/10.1007/978-1-4757-2606-0
  doi: 10.1007/978-1-4757-2606-0
  "The paper's ref. 25 for the sentence compiled here. Bibliographic record only; the book was not consulted at source, so no theorem or section number is cited."

PAPER: Kolmogorov, "Three approaches to the quantitative definition of information", Int. J. Computer Mathematics 2(1-4):157-168 (1968)
  url: https://doi.org/10.1080/00207166808803030
  doi: 10.1080/00207166808803030
  "The paper's ref. 23, which the paper cites in its 1965 Problems of Information Transmission form. This entry is the 1968 reprint, the only record of the article that was fetched; the record of the 1965 original was not fetched, so its volume and page range are not given. Content not consulted at source."

PAPER: Solomonoff, "A formal theory of inductive inference. Part I", Information and Control 7(1):1-22 (1964)
  url: https://doi.org/10.1016/S0019-9958(64)90223-2
  doi: 10.1016/S0019-9958(64)90223-2
  "The paper's ref. 70 for the sentence compiled here. Bibliographic record only; content not consulted at source."
-/

import Mathlib.Computability.Halting
import Mathlib.Data.Nat.Log
import Mathlib.Tactic
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel
import PhysProof.Foundations.AlgorithmicInfo.KolmogorovComplexity

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

/-! # PhysProof.Foundations.AlgorithmicInfo.KolmogorovUncomputable
One-line answer: for Mathlib's `Nat.Partrec.Code` numbering with the INDEX as
the program, the least index of a program printing `x` on input 0 (`Kc`) is not
computable, no computable finder comes within any constant number of bits of
it, a fuel-bounded search approaches it from above with no computable stopping
rule, and charging the bits of the fuel makes the cost computable again.
## Main definitions  `Kc`, `bitLen`, `KcFuel`, `interest`, `UpperSemicomputable`,
`fuelCost`, `KT`, `codeInterp`, `idInterp`
## Main results      Headline: `no_computable_unbounded_lower_bound` (the one fixed-point argument),
`no_computable_finder_up_to_additive_bits`, `K_not_computable_of_simulates`. Also:
`Kc_not_computable`, `bitLen_Kc_not_computable` (derived from it);
`no_computable_finder_up_to_computable_slack`;
`KcFuel_primrec`, `KcFuel_eventually_eq`, `Kc_upperSemicomputable`;
`generic_modulus_iff_computable` and its instances `no_computable_boredom_time_any_observer`,
`permanent_not_re` (beside the elementary positive fact `not_permanent_re`),
`no_computable_patience`, `plateau_before_progress`, `late_interest`; `KT_le`, `KT_isLeast`, `min_fuelCost_computable`;
`general_interpreter_mutant_false`, `K_codeInterp_off_image`.
## Why this matters  Schmidhuber (2009) says in its Introduction that "there is
no general way of finding the shortest program computing any given data" and
names "a computable measure of the compressor's progress" among the crucial
ingredients of its framework. These are the textbook facts behind the two
sentences, with `Computable` in the type.
## Where it breaks   One concrete numbering, not shown additively optimal; the
resource is `evaln` fuel, not a step count; sizes are indices unless `bitLen`
is literally taken; the in-tree bridge sees unary strings only.
Provenance: 2026-10-05, staged from the Schmidhuber-2009 scoping pass. -/

namespace PhysProof.KolmogorovUncomputable

open Nat.Partrec (Code)
open Nat.Partrec.Code
open Encodable Denumerable

/-! ## Part A — least-index complexity of the `Code` numbering (Mathlib only) -/

/-- Bookkeeping (pigeonhole): an injective `g : ℕ → ℕ` exceeds every bound. -/
theorem unbounded_of_injective {g : ℕ → ℕ} (hg : Function.Injective g) (b : ℕ) :
    ∃ x, b < g x := by
  obtain ⟨_, ⟨x, rfl⟩, hx⟩ := (Set.infinite_range_of_injective hg).exists_gt b
  exact ⟨x, hx⟩

/-- Bookkeeping: every datum has a program, the constant code `Code.const x`. -/
theorem exists_program (x : ℕ) : ∃ e : ℕ, x ∈ eval (ofNat Code e) 0 :=
  ⟨encode (Code.const x), by rw [ofNat_encode, eval_const]; exact Part.mem_some x⟩

open Classical in
/-- **Least-index complexity for the `Code` numbering.** `Kc x` is the least
    index `e`, in Mathlib's numbering of `Nat.Partrec.Code`, of a program that
    prints `x` when run on input `0`. The program IS its index; nothing here
    shows this numbering to be an additively optimal universal machine, so
    `Kc` is not claimed to be Kolmogorov complexity up to a constant. -/
noncomputable def Kc (x : ℕ) : ℕ := Nat.find (exists_program x)

open Classical in
/-- Bookkeeping (`Nat.find` API): the program with index `Kc x` prints `x`. -/
theorem Kc_spec (x : ℕ) : x ∈ eval (ofNat Code (Kc x)) 0 := Nat.find_spec (exists_program x)

open Classical in
/-- Bookkeeping (`Nat.find` API): `Kc x` is below the index of any code printing `x`. -/
theorem Kc_le_of_mem {x : ℕ} {c : Code} (h : x ∈ eval c 0) : Kc x ≤ encode c :=
  Nat.find_min' (exists_program x) (by rw [ofNat_encode]; exact h)

open Classical in
/-- Bookkeeping (`Nat.find` API): `Kc x` is below any index whose program prints `x`. -/
theorem Kc_le_of_mem_ofNat {x e : ℕ} (h : x ∈ eval (ofNat Code e) 0) : Kc x ≤ e :=
  Nat.find_min' (exists_program x) h

/-- Thin supporting lemma: `Kc` is injective, because one program has at most
    one output (the injectivity comes from the machine, not from the definition). -/
theorem Kc_injective : Function.Injective Kc := by
  intro x y hxy
  have hx := Kc_spec x
  rw [hxy] at hx
  exact Part.mem_unique hx (Kc_spec y)

/-- Thin supporting lemma: beyond any bound there is a datum of larger least index. -/
theorem exists_Kc_gt (b : ℕ) : ∃ x : ℕ, b < Kc x := unbounded_of_injective Kc_injective b

/-- Thin supporting lemma: `Kc` sits below a computable function, the index of
    the constant code. -/
theorem Kc_le_const (x : ℕ) : Kc x ≤ encode (Code.const x) :=
  Kc_le_of_mem (by rw [eval_const]; exact Part.mem_some x)

/-- Thin (sanity value): program `0` is `Code.zero`, which prints `0`. -/
theorem Kc_zero : Kc 0 = 0 := by
  have h : (0 : ℕ) ∈ eval Code.zero 0 := by
    have h0 : (0 : ℕ) ∈ eval (Code.const 0) 0 := by rw [eval_const]; exact Part.mem_some 0
    exact h0
  have h2 : encode Code.zero = 0 := rfl
  have := Kc_le_of_mem h
  omega

/-- Thin (sanity value): `Kc` is not constant, so the theorems below are not
    about a degenerate function. -/
theorem Kc_one_pos : 0 < Kc 1 := by
  rcases Nat.eq_zero_or_pos (Kc 1) with h | h
  · exact absurd (Kc_injective (h.trans Kc_zero.symm)) (by decide)
  · exact h

/-- Bit length of the `p`-th binary string in length-lexicographic order,
    `⌊log₂ (p + 1)⌋`. Bits enter this file only through `bitLen`; everywhere
    else sizes are indices. -/
def bitLen (p : ℕ) : ℕ := Nat.log 2 (p + 1)

/-- Thin supporting lemma: `bitLen` is monotone. -/
theorem bitLen_mono : Monotone bitLen := fun _ _ h => Nat.log_mono_right (by omega)

/-- Thin supporting lemma: `bitLen p ≤ p`. -/
theorem bitLen_le_self (p : ℕ) : bitLen p ≤ p := by
  unfold bitLen
  have : Nat.log 2 (p + 1) < p + 1 := Nat.log_lt_of_lt_pow (by omega) Nat.lt_two_pow_self
  omega

/-- Thin supporting lemma (pigeonhole in bits): beyond any bound there is a
    datum whose least-index program is longer in bits. -/
theorem exists_bitLen_Kc_gt (b : ℕ) : ∃ x : ℕ, b < bitLen (Kc x) := by
  obtain ⟨x, hx⟩ := exists_Kc_gt (2 ^ (b + 1))
  refine ⟨x, ?_⟩
  unfold bitLen
  have h1 : 2 ^ (b + 1) ≤ Kc x + 1 := by omega
  have := Nat.log_mono_right (b := 2) h1
  rw [Nat.log_pow (by omega)] at this
  omega

/-- Thin (name check): `bitLen (Kc x)` is the minimum bit length over ALL
    programs for `x`, not merely the bit length of the least index, so "length
    in bits of a shortest program (for this numbering)" is an honest reading. -/
theorem bitLen_Kc_is_min (x : ℕ) :
    (∃ e, x ∈ eval (ofNat Code e) 0 ∧ bitLen e = bitLen (Kc x)) ∧
    ∀ e, x ∈ eval (ofNat Code e) 0 → bitLen (Kc x) ≤ bitLen e :=
  ⟨⟨Kc x, Kc_spec x, rfl⟩, fun _ h => bitLen_mono (Kc_le_of_mem_ofNat h)⟩

/-- Bookkeeping: `2 ^ k` is primitive recursive. -/
theorem primrec_two_pow : Primrec (fun k : ℕ => 2 ^ k) := by
  have hstep : Primrec₂ (fun (_ : ℕ) (ih : ℕ) => 2 * ih) :=
    (Primrec.nat_mul.comp (Primrec.const 2) Primrec.snd).to₂
  refine (Primrec.nat_rec₁ 1 hstep).of_eq (fun k => ?_)
  induction k with
  | zero => rfl
  | succ k ih => simp only [ih]; rw [pow_succ]; ring

/-- Bookkeeping: `bitLen` is computable (search for the first `k` with
    `p + 1 < 2 ^ (k + 1)`). -/
theorem bitLen_computable : Computable bitLen := by
  have hdec : Computable₂ (fun (p : ℕ) (k : ℕ) => decide (p + 1 < 2 ^ (k + 1))) := by
    have h1 : Computable (fun q : ℕ × ℕ => q.1 + 1) := Computable.succ.comp Computable.fst
    have h2 : Computable (fun q : ℕ × ℕ => 2 ^ (q.2 + 1)) :=
      primrec_two_pow.to_comp.comp (Computable.succ.comp Computable.snd)
    obtain ⟨inst, hlt⟩ := Primrec.nat_lt
    exact (hlt.to_comp.comp (h1.pair h2)).of_eq (fun q => by simp)
  refine (Partrec.rfind hdec.partrec₂).of_eq_tot (fun p => ?_)
  rw [Nat.mem_rfind]
  unfold bitLen
  refine ⟨?_, fun {m} hm => ?_⟩
  · simpa using Nat.lt_pow_succ_log_self (by omega : 1 < 2) (p + 1)
  · have : 2 ^ (m + 1) ≤ p + 1 :=
      le_trans (Nat.pow_le_pow_right (by omega) hm) (Nat.pow_log_le_self 2 (by omega))
    simpa using this

/-- **No computable unbounded lower bound on `Kc`** (the Berry / Kleene
    argument, proved here once). A computable `L` with `L ≤ Kc` pointwise
    cannot be unbounded: by Kleene's second recursion theorem
    (`Nat.Partrec.Code.fixed_point₂`) some code `c` searches for the first `x`
    with `encode c < L x` and prints it, so `Kc x ≤ encode c < L x ≤ Kc x`.
    The machine is Mathlib's `Nat.Partrec.Code` numbering run on input 0,
    with the index as the program: `Kc` is the least-index complexity of
    that one numbering, which is not shown to be additively optimal, so this
    is not a theorem about Kolmogorov complexity up to a constant; no running
    time or fuel enters. Textbook (Kolmogorov, Chaitin; not consulted at
    source). The three
    hypotheses are jointly unsatisfiable (that is the theorem) and each is
    needed: dropping any one leaves a model (examples after
    `computable_finder_exists`). Every uncomputability and undecidability
    statement about `Kc`, `KcFuel` and the in-tree `kolmogorovComplexity` in
    this file is derived from this theorem; `fixed_point₂` is used nowhere
    else. -/
theorem no_computable_unbounded_lower_bound (L : ℕ → ℕ) (hL : Computable L)
    (hle : ∀ x, L x ≤ Kc x) (hunb : ∀ b, ∃ x, b < L x) : False := by
  let f : Code → ℕ →. ℕ := fun c _ => Nat.rfind (fun x => Part.some (decide (encode c < L x)))
  have hdec : Computable₂ (fun (a : Code × ℕ) (x : ℕ) => decide (encode a.1 < L x)) := by
    have h1 : Computable (fun p : (Code × ℕ) × ℕ => encode p.1.1) :=
      Computable.encode.comp (Computable.fst.comp Computable.fst)
    have h2 : Computable (fun p : (Code × ℕ) × ℕ => L p.2) := hL.comp Computable.snd
    obtain ⟨inst, hlt⟩ := Primrec.nat_lt
    exact (hlt.to_comp.comp (h1.pair h2)).of_eq (fun p => by simp)
  have hf : Partrec₂ f :=
    Partrec.rfind (p := fun (a : Code × ℕ) (x : ℕ) =>
      (Part.some (decide (encode a.1 < L x)) : Part Bool)) hdec.partrec₂
  obtain ⟨c, hc⟩ := fixed_point₂ hf
  obtain ⟨x₀, hx₀⟩ := hunb (encode c)
  have hdom : (f c 0).Dom := by
    change (Nat.rfind _).Dom
    apply Nat.rfind_dom.mpr
    exact ⟨x₀, by simpa using hx₀, fun _ => trivial⟩
  have hymem : (f c 0).get hdom ∈ f c 0 := Part.get_mem hdom
  have hspec : encode c < L ((f c 0).get hdom) := by
    have := Nat.rfind_spec hymem
    simpa using this
  have h1 : Kc ((f c 0).get hdom) ≤ encode c := Kc_le_of_mem (by rw [hc]; exact hymem)
  have h2 := hle ((f c 0).get hdom)
  omega

/-- **The least-index complexity `Kc` is not computable** (`Computable` is in
    the type). The instance `L = Kc` of `no_computable_unbounded_lower_bound`;
    it is the standard reading of the paper's sentence for ONE concrete
    numbering, and is textbook mathematics. -/
theorem Kc_not_computable : ¬ Computable Kc := fun hK =>
  no_computable_unbounded_lower_bound Kc hK (fun _ => le_rfl) exists_Kc_gt

/-- **The bit length of the least-index program is not computable.** The
    instance `L = bitLen ∘ Kc` of `no_computable_unbounded_lower_bound`. It
    does not follow from `Kc_not_computable` by composing with `bitLen`, which
    is not injective; it is a second instance of the same theorem. -/
theorem bitLen_Kc_not_computable : ¬ Computable (fun x => bitLen (Kc x)) := fun hK =>
  no_computable_unbounded_lower_bound _ hK (fun x => bitLen_le_self (Kc x)) exists_bitLen_Kc_gt

/-- Running maximum of `t` on `[0, n]` (a monotone computable majorant of `t`). -/
def runMax (t : ℕ → ℕ) (n : ℕ) : ℕ :=
  Nat.rec (motive := fun _ => ℕ) (t 0) (fun y IH => max IH (t (y + 1))) n

/-- Bookkeeping: `runMax t b` dominates `t n` for every `n ≤ b`. -/
theorem runMax_ge (t : ℕ → ℕ) : ∀ b n, n ≤ b → t n ≤ runMax t b := by
  intro b
  induction b with
  | zero =>
    intro n hn
    have h0 : n = 0 := by omega
    subst h0
    exact le_rfl
  | succ b ih =>
    intro n hn
    change t n ≤ max (runMax t b) (t (b + 1))
    rcases Nat.lt_or_ge n (b + 1) with h | h
    · exact le_trans (ih n (by omega)) (le_max_left _ _)
    · have h1 : n = b + 1 := by omega
      subst h1
      exact le_max_right _ _

/-- Bookkeeping: `runMax t` is monotone. -/
theorem runMax_mono (t : ℕ → ℕ) : Monotone (runMax t) :=
  monotone_nat_of_le_succ (fun n => by
    change runMax t n ≤ max (runMax t n) (t (n + 1))
    exact le_max_left _ _)

/-- Bookkeeping: the running maximum of a computable function is computable. -/
theorem runMax_computable {t : ℕ → ℕ} (ht : Computable t) : Computable (runMax t) := by
  have hh : Computable₂ (fun (_ : ℕ) (p : ℕ × ℕ) => max p.2 (t (p.1 + 1))) := by
    have h1 : Computable (fun q : ℕ × (ℕ × ℕ) => q.2.2) := Computable.snd.comp Computable.snd
    have h2 : Computable (fun q : ℕ × (ℕ × ℕ) => t (q.2.1 + 1)) :=
      ht.comp (Computable.succ.comp (Computable.fst.comp Computable.snd))
    exact Primrec.nat_max.to_comp.comp h1 h2
  exact (Computable.nat_rec Computable.id (Computable.const (t 0)) hh).of_eq (fun n => rfl)

/-- **No computable injection stays below a computable function of `Kc`.**
    If `g` is computable and injective and `g x ≤ t (Kc x)` for a computable
    `t`, then the least `n` with `g x ≤ runMax t n` is a computable unbounded
    lower bound on `Kc`, which `no_computable_unbounded_lower_bound` forbids.
    This is the common core of the finder theorems below and of
    `K_not_computable_of_simulates`; it is a repackaging of the same Berry /
    Kleene argument, not a second one. -/
theorem no_computable_injection_below_slack (t g : ℕ → ℕ) (ht : Computable t)
    (hg : Computable g) (hinj : Function.Injective g) (hle : ∀ x, g x ≤ t (Kc x)) : False := by
  have hex : ∀ x, ∃ n, g x ≤ runMax t n :=
    fun x => ⟨Kc x, (hle x).trans (runMax_ge t _ _ le_rfl)⟩
  have hdec : Computable₂ (fun (x : ℕ) (n : ℕ) => decide (g x ≤ runMax t n)) := by
    have h1 : Computable (fun p : ℕ × ℕ => g p.1) := hg.comp Computable.fst
    have h2 : Computable (fun p : ℕ × ℕ => runMax t p.2) :=
      (runMax_computable ht).comp Computable.snd
    obtain ⟨inst, hlt⟩ := Primrec.nat_le
    exact (hlt.to_comp.comp (h1.pair h2)).of_eq (fun p => by simp)
  have hLc : Computable (fun x => Nat.find (hex x)) := by
    refine (Partrec.rfind hdec.partrec₂).of_eq_tot (fun x => ?_)
    rw [Nat.mem_rfind]
    refine ⟨by simpa using Nat.find_spec (hex x), fun {m} hm => ?_⟩
    have := Nat.find_min (hex x) hm
    simpa using this
  refine no_computable_unbounded_lower_bound _ hLc
    (fun x => Nat.find_min' (hex x) ((hle x).trans (runMax_ge t _ _ le_rfl))) (fun b => ?_)
  obtain ⟨x, hx⟩ := unbounded_of_injective hinj (runMax t b)
  refine ⟨x, ?_⟩
  by_contra hcon
  have h1 : g x ≤ runMax t (Nat.find (hex x)) := Nat.find_spec (hex x)
  have h2 := runMax_mono t (not_lt.mp hcon)
  omega

/-- **No computable finder within any computable slack.** For every computable
    `t`, no computable `g` returns for every datum `x` a program for `x` whose
    index is at most `t (Kc x)`. Exact finders (`t = id`) and the factor-two
    form (`t n = 2 * n + 1`) are instances. This compiles the paper's sentence
    "there is no general way of finding the shortest program computing any
    given data" for one concrete numbering. (The scoping verdicts call this
    `no_computable_finder_within_computable_slack`; renamed because the
    name-claim lint reads "within" as a positive claim.) -/
theorem no_computable_finder_up_to_computable_slack (t : ℕ → ℕ) (ht : Computable t) :
    ¬ ∃ g : ℕ → ℕ, Computable g ∧
      ∀ x, x ∈ eval (ofNat Code (g x)) 0 ∧ g x ≤ t (Kc x) := by
  rintro ⟨g, hg, hspec⟩
  refine no_computable_injection_below_slack t g ht hg (fun x y hxy => ?_) (fun x => (hspec x).2)
  have hx := (hspec x).1
  rw [hxy] at hx
  exact Part.mem_unique hx (hspec y).1

/-- **No computable finder within any constant number of bits.** For every
    constant `k`, no computable `g` returns for every datum a program whose bit
    length is within `k` bits of the minimum over all programs for that datum
    (`bitLen_Kc_is_min`). The instance `t n = 2 ^ (k + 1) * (n + 1)` of
    `no_computable_finder_up_to_computable_slack`. Programs are indices in
    Mathlib's `Nat.Partrec.Code` numbering run on input 0 and "bits" is
    `bitLen` of an index, so the minimum is taken in one numbering, which is
    not shown to be additively optimal; it is not Kolmogorov complexity up to
    a constant, and no running time or fuel enters. (The scoping verdicts call
    this `no_computable_finder_within_additive_bits`.) -/
theorem no_computable_finder_up_to_additive_bits (k : ℕ) :
    ¬ ∃ g : ℕ → ℕ, Computable g ∧
      ∀ x, x ∈ eval (ofNat Code (g x)) 0 ∧ bitLen (g x) ≤ bitLen (Kc x) + k := by
  rintro ⟨g, hg, hspec⟩
  refine no_computable_finder_up_to_computable_slack (fun n => 2 ^ (k + 1) * (n + 1))
    ((Primrec.nat_mul.comp (Primrec.const (2 ^ (k + 1))) Primrec.succ).to_comp.of_eq
      (fun _ => rfl)) ⟨g, hg, fun x => ⟨(hspec x).1, ?_⟩⟩
  have h := (hspec x).2
  unfold bitLen at h
  have h1 : g x + 1 < 2 ^ (Nat.log 2 (g x + 1) + 1) :=
    Nat.lt_pow_succ_log_self (by omega) _
  have h2 : 2 ^ (Nat.log 2 (g x + 1) + 1) ≤ 2 ^ (Nat.log 2 (Kc x + 1) + k + 1) :=
    Nat.pow_le_pow_right (by omega) (by omega)
  have h3 : 2 ^ Nat.log 2 (Kc x + 1) ≤ Kc x + 1 := Nat.pow_log_le_self 2 (by omega)
  have h4 : 2 ^ (Nat.log 2 (Kc x + 1) + k + 1) = 2 ^ (k + 1) * 2 ^ Nat.log 2 (Kc x + 1) := by
    rw [add_assoc, pow_add, mul_comm]
  have h5 : 2 ^ (k + 1) * 2 ^ Nat.log 2 (Kc x + 1) ≤ 2 ^ (k + 1) * (Kc x + 1) :=
    Nat.mul_le_mul_left _ h3
  change g x ≤ 2 ^ (k + 1) * (Kc x + 1)
  omega

/-- Thin (positive control): a program finder WITHOUT minimality is computable,
    `x ↦ encode (Code.const x)`. So the finder theorems are carried by the
    size bound, not by the demand for a program. -/
theorem computable_finder_exists :
    ∃ g : ℕ → ℕ, Computable g ∧ ∀ x, x ∈ eval (ofNat Code (g x)) 0 :=
  ⟨fun x => encode (Code.const x), Computable.encode.comp primrec_const.to_comp,
    fun x => by rw [ofNat_encode, eval_const]; exact Part.mem_some x⟩

/-- Control: dropping "unbounded" from `no_computable_unbounded_lower_bound` leaves a model. -/
example : ∃ L : ℕ → ℕ, Computable L ∧ ∀ x, L x ≤ Kc x :=
  ⟨fun _ => 0, Computable.const 0, fun _ => Nat.zero_le _⟩

/-- Control: dropping "computable" leaves a model (`Kc` itself). -/
example : ∃ L : ℕ → ℕ, (∀ x, L x ≤ Kc x) ∧ ∀ b, ∃ x, b < L x :=
  ⟨Kc, fun _ => le_rfl, exists_Kc_gt⟩

/-- Control: dropping "below `Kc`" leaves a model (the identity). -/
example : ∃ L : ℕ → ℕ, Computable L ∧ ∀ b, ∃ x, b < L x :=
  ⟨id, Computable.id, fun b => ⟨b + 1, Nat.lt_succ_self b⟩⟩

/-- Control for the finder theorems: without `Computable` a finder of minimal
    bit length exists (`Kc` itself), so they are carried by the word
    `Computable`; without the size bound it is `computable_finder_exists`. -/
example : ∃ g : ℕ → ℕ, ∀ x, x ∈ eval (ofNat Code (g x)) 0 ∧ bitLen (g x) ≤ bitLen (Kc x) :=
  ⟨Kc, fun x => ⟨Kc_spec x, le_rfl⟩⟩

/-! ## Part B — fuel-bounded approximation from above, with no computable stopping rule -/

/-- "Program `e` prints `x` with `evaln` fuel `t`, or `e` is the index of the
    constant-code fallback for `x`". The first argument of Mathlib's `evaln`
    is FUEL (it bounds the size of every input a sub-program is run on and the
    depth of `prec` / `rfind'` unfolding), not a step count. -/
def printsWithinFuel (t e x : ℕ) : Bool :=
  decide (evaln t (ofNat Code e) 0 = some x) || decide (e = encode (Code.const x))

/-- Bookkeeping: the fallback index always satisfies `printsWithinFuel`. -/
theorem exists_printsWithinFuel (t x : ℕ) : ∃ e : ℕ, printsWithinFuel t e x = true :=
  ⟨encode (Code.const x), by simp [printsWithinFuel]⟩

/-- **Fuel-bounded least index.** `KcFuel t x` is the least program index that
    prints `x` with `evaln` fuel `t`, capped by the index of the constant code.
    (The scoping probes called this `Kt`; renamed because it is NOT Levin's
    `Kt`, and because the resource is fuel and the value is an index.) The
    fallback clause is the designer's choice and is what `KcFuel 0 x` returns. -/
def KcFuel (t x : ℕ) : ℕ := Nat.find (exists_printsWithinFuel t x)

/-- Bookkeeping (`Nat.find` API): `KcFuel t x` prints `x` with fuel `t`, or is the fallback. -/
theorem KcFuel_spec (t x : ℕ) :
    evaln t (ofNat Code (KcFuel t x)) 0 = some x ∨ KcFuel t x = encode (Code.const x) := by
  have hs : printsWithinFuel t (KcFuel t x) x = true := Nat.find_spec (exists_printsWithinFuel t x)
  simpa [printsWithinFuel] using hs

/-- Bookkeeping (`Nat.find` API): minimality of `KcFuel t x`. -/
theorem KcFuel_le_of (t x e : ℕ)
    (h : evaln t (ofNat Code e) 0 = some x ∨ e = encode (Code.const x)) : KcFuel t x ≤ e :=
  Nat.find_min' (exists_printsWithinFuel t x) (by simpa [printsWithinFuel] using h)

/-- Bookkeeping: `printsWithinFuel` is primitive recursive. -/
theorem printsWithinFuel_primrec :
    Primrec (fun p : (ℕ × ℕ) × ℕ => printsWithinFuel p.1.1 p.2 p.1.2) := by
  have ht : Primrec (fun p : (ℕ × ℕ) × ℕ => p.1.1) := Primrec.fst.comp Primrec.fst
  have hx : Primrec (fun p : (ℕ × ℕ) × ℕ => p.1.2) := Primrec.snd.comp Primrec.fst
  have he : Primrec (fun p : (ℕ × ℕ) × ℕ => p.2) := Primrec.snd
  have hcode : Primrec (fun p : (ℕ × ℕ) × ℕ => ofNat Code p.2) := (Primrec.ofNat Code).comp he
  have hev : Primrec (fun p : (ℕ × ℕ) × ℕ => evaln p.1.1 (ofNat Code p.2) 0) :=
    primrec_evaln.comp ((ht.pair hcode).pair (Primrec.const 0))
  have hsome : Primrec (fun p : (ℕ × ℕ) × ℕ => some p.1.2) := Primrec.option_some.comp hx
  have h1 : Primrec (fun p : (ℕ × ℕ) × ℕ =>
      decide (evaln p.1.1 (ofNat Code p.2) 0 = some p.1.2)) := Primrec.eq.decide.comp hev hsome
  have hconst : Primrec (fun p : (ℕ × ℕ) × ℕ => encode (Code.const p.1.2)) :=
    Primrec.encode.comp (primrec_const.comp hx)
  have h2 : Primrec (fun p : (ℕ × ℕ) × ℕ => decide (p.2 = encode (Code.const p.1.2))) :=
    Primrec.eq.decide.comp he hconst
  exact (Primrec.or.comp h1 h2).of_eq (fun p => by simp [printsWithinFuel])

/-- Bookkeeping: `KcFuel` as a bounded search below the fallback index. -/
theorem KcFuel_eq_findIdx (t x : ℕ) :
    KcFuel t x =
      (List.range (encode (Code.const x) + 1)).findIdx (fun e => printsWithinFuel t e x) := by
  have hex : ∃ e ∈ List.range (encode (Code.const x) + 1), printsWithinFuel t e x = true :=
    ⟨encode (Code.const x), by simp, by simp [printsWithinFuel]⟩
  have hlt := List.findIdx_lt_length_of_exists hex
  unfold KcFuel
  rw [Nat.find_eq_iff]
  constructor
  · have := List.findIdx_getElem (w := hlt)
    simpa using this
  · intro n hn
    have := List.not_of_lt_findIdx hn
    simpa using this

/-- **The fuel-bounded least index is primitive recursive**, uniformly in
    (fuel, datum): a bounded search below the primitive recursive bound
    `encode (Code.const x)`. All non-computability in this file therefore
    lives in the limit `t → ∞`. Routine. -/
theorem KcFuel_primrec : Primrec₂ KcFuel := by
  have hrange : Primrec (fun p : ℕ × ℕ => List.range (encode (Code.const p.2) + 1)) :=
    Primrec.list_range.comp
      (Primrec.succ.comp (Primrec.encode.comp (primrec_const.comp Primrec.snd)))
  have hp : Primrec₂ (fun (p : ℕ × ℕ) (e : ℕ) => printsWithinFuel p.1 e p.2) :=
    printsWithinFuel_primrec
  exact (Primrec.list_findIdx hrange hp).of_eq (fun p => (KcFuel_eq_findIdx p.1 p.2).symm)

/-- Thin (corollary of `KcFuel_primrec`): `KcFuel` is computable. -/
theorem KcFuel_computable : Computable₂ KcFuel := KcFuel_primrec.to_comp

/-- Supporting lemma (bookkeeping): more fuel never hurts, `KcFuel · x` is antitone. -/
theorem KcFuel_antitone (x : ℕ) : Antitone (fun t => KcFuel t x) := by
  intro s t hst
  apply KcFuel_le_of
  rcases KcFuel_spec s x with h | h
  · exact Or.inl (evaln_mono hst h)
  · exact Or.inr h

/-- Supporting lemma (bookkeeping): the fuel-bounded index is never below `Kc`. -/
theorem Kc_le_KcFuel (t x : ℕ) : Kc x ≤ KcFuel t x := by
  rcases KcFuel_spec t x with h | h
  · exact Kc_le_of_mem_ofNat (evaln_sound h)
  · exact (Kc_le_const x).trans (le_of_eq h.symm)

/-- **The fuel-bounded search reaches `Kc` after finitely much fuel**
    (from `evaln_complete`): the limit of the approximation IS `Kc`. -/
theorem KcFuel_eventually_eq (x : ℕ) : ∃ T, ∀ t, T ≤ t → KcFuel t x = Kc x := by
  obtain ⟨k, hk⟩ := evaln_complete.mp (Kc_spec x)
  refine ⟨k, fun t ht => le_antisymm ?_ (Kc_le_KcFuel t x)⟩
  exact KcFuel_le_of t x _ (Or.inl (evaln_mono ht hk))

/-- Supporting lemma (bookkeeping): with fuel `0` nothing has run, so
    `KcFuel 0 x` is the fallback index by fiat. -/
theorem KcFuel_zero (x : ℕ) : KcFuel 0 x = encode (Code.const x) := by
  rcases KcFuel_spec 0 x with h | h
  · simp [evaln] at h
  · exact h

/-- Bookkeeping: for `n ≥ 2` the right component of `Nat.unpair n` is below `n`. -/
theorem unpair_right_lt {n : ℕ} (hn : 2 ≤ n) : (Nat.unpair n).2 < n := by
  refine lt_of_le_of_ne (Nat.unpair_right_le n) (fun h => ?_)
  have hp : Nat.pair (Nat.unpair n).1 (Nat.unpair n).2 = n := Nat.pair_unpair n
  rw [h] at hp
  unfold Nat.pair at hp
  split_ifs at hp with hlt
  · have h2 : 2 * n ≤ n * n := Nat.mul_le_mul_right n hn
    omega
  · have h0 : (Nat.unpair n).1 = 0 := by
      have : (Nat.unpair n).1 * (Nat.unpair n).1 + (Nat.unpair n).1 = 0 := by omega
      omega
    omega

/-- Thin (name-trap check): with fuel `1` EVERY datum already has a program
    that prints it (its `pair`-decomposition tree; such programs have
    unbounded size and run to completion). So `evaln`'s first argument is not a step count,
    and from fuel `1` on the fallback clause of `printsWithinFuel` is no
    longer needed for `KcFuel` to be well defined. Whether the fallback index
    can still be the one selected at positive fuel is not checked. -/
theorem fuel_one_prints_everything (x : ℕ) : ∃ c : Code, evaln 1 c 0 = some x := by
  induction x using Nat.strong_induction_on with
  | _ x ih =>
    rcases Nat.lt_or_ge x 2 with hx | hx
    · interval_cases x
      · exact ⟨Code.zero, by simp [evaln]⟩
      · exact ⟨Code.succ, by simp [evaln]⟩
    · obtain ⟨ca, ha⟩ := ih (Nat.unpair x).1 (Nat.unpair_lt (by omega))
      obtain ⟨cb, hb⟩ := ih (Nat.unpair x).2 (unpair_right_lt hx)
      exact ⟨Code.pair ca cb, by simp [evaln, ha, hb, Nat.pair_unpair]⟩

/-- Upper semicomputability: `f` is the pointwise limit of a computable
    approximation that is non-increasing in its second argument and eventually
    equal to `f`. -/
def UpperSemicomputable {α : Type} [Primcodable α] (f : α → ℕ) : Prop :=
  ∃ g : α → ℕ → ℕ, Computable₂ g ∧ (∀ a, Antitone (g a)) ∧
    ∀ a, ∃ T, ∀ t, T ≤ t → g a t = f a

/-- Thin (positive control on the definition): every computable function is
    upper semicomputable, by the constant approximation. -/
theorem upperSemicomputable_of_computable (f : ℕ → ℕ) (hf : Computable f) :
    UpperSemicomputable f :=
  ⟨fun a _ => f a, hf.comp Computable.fst, fun _ _ _ _ => le_rfl, fun _ => ⟨0, fun _ _ => rfl⟩⟩

open Classical in
/-- Thin (negative control on the definition): the halting indicator on codes
    is NOT upper semicomputable, so `UpperSemicomputable` is not satisfied by
    every function. An approximation from above would make "does not halt on
    input 0" recursively enumerable, against Mathlib's
    `ComputablePred.halting_problem_not_re`, used here as a black box. -/
theorem halting_indicator_not_upperSemicomputable :
    ¬ UpperSemicomputable (fun c : Code => if (eval c 0).Dom then 1 else 0) := by
  rintro ⟨g, hg, hanti, hlim⟩
  apply ComputablePred.halting_problem_not_re 0
  have hiff : ∀ c : Code, (∃ t, g c t = 0) ↔ ¬ (eval c 0).Dom := by
    intro c
    obtain ⟨T, hT⟩ := hlim c
    constructor
    · rintro ⟨t, ht⟩ hdom
      have h1 := hT (max t T) (le_max_right _ _)
      have h2 : g c (max t T) ≤ g c t := hanti c (le_max_left _ _)
      simp only [hdom, if_true] at h1
      omega
    · intro hnd
      refine ⟨T, ?_⟩
      have := hT T le_rfl
      simpa [hnd] using this
  have hdec : Computable₂ (fun (c : Code) (t : ℕ) => decide (g c t = 0)) := by
    have h1 : Computable (fun p : Code × ℕ => g p.1 p.2) := hg
    exact Primrec.eq.decide.to_comp.comp h1 (Computable.const 0)
  have hp : Partrec (fun c : Code =>
      Nat.rfind (fun t => (Part.some (decide (g c t = 0)) : Part Bool))) :=
    Partrec.rfind hdec.partrec₂
  refine hp.dom_re.of_eq (fun c => ?_)
  refine Nat.rfind_dom.trans ?_
  rw [← hiff]
  constructor
  · rintro ⟨t, ht, _⟩
    exact ⟨t, by simpa using ht⟩
  · rintro ⟨t, ht⟩
    exact ⟨t, by simpa using ht, fun _ => trivial⟩

/-- **`Kc` is upper semicomputable** though not computable: `KcFuel` is a
    primitive recursive non-increasing approximation with limit `Kc`. This is
    the positive half of Part B; textbook (approximation from above). The
    definition has content: computable functions satisfy it
    (`upperSemicomputable_of_computable`), the halting indicator does not
    (`halting_indicator_not_upperSemicomputable`). -/
theorem Kc_upperSemicomputable : UpperSemicomputable Kc :=
  ⟨fun x t => KcFuel t x,
   KcFuel_computable.comp₂ Computable.snd.to₂ Computable.fst.to₂,
   KcFuel_antitone, KcFuel_eventually_eq⟩

/-! ### The generic limit lemma (no Kolmogorov complexity, no machine) -/

/-- Thin (six-line generic lemma, first implication): a computable
    approximation `g` converging pointwise to a non-computable `f` has no
    computable modulus. No antitonicity is used. -/
theorem generic_no_computable_modulus {f : ℕ → ℕ} (hf : ¬ Computable f)
    (g : ℕ → ℕ → ℕ) (hg : Computable₂ g)
    (hlim : ∀ x, ∃ T, ∀ t, T ≤ t → g t x = f x) :
    ¬ ∃ B : ℕ → ℕ, Computable B ∧ ∀ x t, B x ≤ t → g t x = g (B x) x := by
  rintro ⟨B, hB, hstab⟩
  apply hf
  have hcomp : Computable (fun x => g (B x) x) := hg.comp hB Computable.id
  refine hcomp.of_eq (fun x => ?_)
  obtain ⟨T, hT⟩ := hlim x
  have h1 := hstab x (max T (B x)) (le_max_right _ _)
  have h2 := hT (max T (B x)) (le_max_left _ _)
  rw [← h1, h2]

/-- Thin (generic lemma, second implication): decidable permanence gives a
    computable modulus, by searching for the first permanent time. -/
theorem generic_modulus_of_decidable (g : ℕ → ℕ → ℕ)
    (hstab : ∀ x, ∃ s, ∀ t, s ≤ t → g t x = g s x)
    (hdecP : ComputablePred (fun p : ℕ × ℕ => ∀ t, p.1 ≤ t → g t p.2 = g p.1 p.2)) :
    ∃ B : ℕ → ℕ, Computable B ∧ ∀ x t, B x ≤ t → g t x = g (B x) x := by
  obtain ⟨inst, hdec⟩ := hdecP
  have hp : Partrec₂ (fun (x : ℕ) (s : ℕ) =>
      (Part.some (@decide _ (inst (s, x))) : Part Bool)) :=
    (hdec.comp (Computable.snd.pair Computable.fst)).partrec
  have hdomx : ∀ x,
      (Nat.rfind (fun s => (Part.some (@decide _ (inst (s, x))) : Part Bool))).Dom := by
    intro x
    apply Nat.rfind_dom.mpr
    obtain ⟨s, hs⟩ := hstab x
    exact ⟨s, by simpa using hs, fun _ => Part.some_dom _⟩
  refine ⟨fun x =>
      (Nat.rfind (fun s => (Part.some (@decide _ (inst (s, x))) : Part Bool))).get (hdomx x),
    (Partrec.rfind hp).of_eq_tot (fun x => Part.get_mem (hdomx x)), fun x t ht => ?_⟩
  have hspec := Nat.rfind_spec (Part.get_mem (hdomx x))
  have hperm : ∀ t,
      (Nat.rfind (fun s => (Part.some (@decide _ (inst (s, x))) : Part Bool))).get (hdomx x) ≤ t →
      g t x = g ((Nat.rfind (fun s =>
        (Part.some (@decide _ (inst (s, x))) : Part Bool))).get (hdomx x)) x := by
    simpa using hspec
  exact hperm t ht

/-- Thin (generic lemma, third implication): if the limit `f` of a computable
    non-increasing approximation is computable, permanence is decidable
    (permanence at `s` is `g s x = f x`). -/
theorem generic_decidable_of_limit_computable (f : ℕ → ℕ) (g : ℕ → ℕ → ℕ) (hg : Computable₂ g)
    (hanti : ∀ x, Antitone (fun t => g t x))
    (hlim : ∀ x, ∃ T, ∀ t, T ≤ t → g t x = f x) (hf : Computable f) :
    ComputablePred (fun p : ℕ × ℕ => ∀ t, p.1 ≤ t → g t p.2 = g p.1 p.2) := by
  have hiff : ∀ p : ℕ × ℕ, (g p.1 p.2 = f p.2) ↔ (∀ t, p.1 ≤ t → g t p.2 = g p.1 p.2) := by
    rintro ⟨s, x⟩
    obtain ⟨T, hT⟩ := hlim x
    have hge : ∀ t, f x ≤ g t x := fun t => by
      rw [← hT (max t T) (le_max_right _ _)]; exact hanti x (le_max_left _ _)
    constructor
    · intro h t ht
      exact le_antisymm (hanti x ht) (by rw [h]; exact hge t)
    · intro h
      change g s x = f x
      rw [← h (max s T) (le_max_left _ _), hT _ (le_max_right _ _)]
  have h0 : ComputablePred (fun p : ℕ × ℕ => g p.1 p.2 = f p.2) := by
    refine ComputablePred.computable_iff.mpr ⟨fun p => decide (g p.1 p.2 = f p.2), ?_, ?_⟩
    · have h1 : Computable (fun p : ℕ × ℕ => g p.1 p.2) := hg
      have h2 : Computable (fun p : ℕ × ℕ => f p.2) := hf.comp Computable.snd
      exact Primrec.eq.decide.to_comp.comp h1 h2
    · funext p; simp
  exact h0.of_eq hiff

/-- **The generic limit lemma.** For ANY `f` and ANY computable non-increasing
    approximation `g` of `f`: a computable modulus exists iff `f` is
    computable, and permanence is decidable iff `f` is computable. Folklore
    (the standard limit-lemma argument); it is why the "boredom" statements
    below are the uncomputability of `Kc` restated, not further results. Both
    sides can be true (example after `permanent_decidable_per_datum`). -/
theorem generic_modulus_iff_computable (f : ℕ → ℕ) (g : ℕ → ℕ → ℕ) (hg : Computable₂ g)
    (hanti : ∀ x, Antitone (fun t => g t x))
    (hlim : ∀ x, ∃ T, ∀ t, T ≤ t → g t x = f x) :
    ((∃ B : ℕ → ℕ, Computable B ∧ ∀ x t, B x ≤ t → g t x = g (B x) x) ↔ Computable f) ∧
    (ComputablePred (fun p : ℕ × ℕ => ∀ t, p.1 ≤ t → g t p.2 = g p.1 p.2) ↔ Computable f) := by
  have hstab : ∀ x, ∃ s, ∀ t, s ≤ t → g t x = g s x := fun x => by
    obtain ⟨T, hT⟩ := hlim x
    exact ⟨T, fun t ht => by rw [hT t ht, hT T le_rfl]⟩
  have h21 : (∃ B : ℕ → ℕ, Computable B ∧ ∀ x t, B x ≤ t → g t x = g (B x) x) →
      Computable f := by
    intro hB
    by_contra hf
    exact generic_no_computable_modulus hf g hg hlim hB
  have h13 := generic_decidable_of_limit_computable f g hg hanti hlim
  have h32 := generic_modulus_of_decidable g hstab
  exact ⟨⟨h21, fun hf => h32 (h13 hf)⟩, ⟨fun h => h21 (h32 h), h13⟩⟩

/-! ### Instances at `Kc`: one uncomputability fact, restated -/

/-- **No computable boredom time, for any observer converging to `Kc`.** For
    EVERY `g` that is computable in (stage, datum) and converges pointwise to
    `Kc` (no monotonicity, no exhaustive search assumed) there is no computable
    bound on the stage of the last change. This is `Kc_not_computable` pushed
    through `generic_no_computable_modulus`, NOT an independent theorem; it
    covers only observers that converge to `Kc`, and says nothing about an
    adaptive compressor that does not. -/
theorem no_computable_boredom_time_any_observer
    (g : ℕ → ℕ → ℕ) (hg : Computable₂ g)
    (hlim : ∀ x, ∃ T, ∀ t, T ≤ t → g t x = Kc x) :
    ¬ ∃ B : ℕ → ℕ, Computable B ∧ ∀ x t, B x ≤ t → g t x = g (B x) x :=
  generic_no_computable_modulus Kc_not_computable g hg hlim

/-- Thin (the instance `g = KcFuel` of the previous theorem): the fuel-bounded
    search has no computable stopping rule. -/
theorem no_computable_boredom_time :
    ¬ ∃ B : ℕ → ℕ, Computable B ∧ ∀ x t, B x ≤ t → KcFuel t x = KcFuel (B x) x :=
  no_computable_boredom_time_any_observer KcFuel KcFuel_computable KcFuel_eventually_eq

/-- Thin (control on the statement's shape): without `Computable` a boredom
    time exists, so the previous theorem is carried by the word `Computable`. -/
theorem boredom_time_exists_noncomputably :
    ∃ B : ℕ → ℕ, ∀ x t, B x ≤ t → KcFuel t x = KcFuel (B x) x := by
  choose T hT using KcFuel_eventually_eq
  exact ⟨T, fun x t ht => by rw [hT x t ht, hT x (T x) le_rfl]⟩

/-- **"No further progress, ever" is undecidable** uniformly in (fuel, datum).
    `Kc_not_computable` pushed through `generic_modulus_iff_computable`, not
    an independent theorem; `permanent_not_re` is the sharper form and
    `permanent_decidable_per_datum` the caveat on the quantifier order. -/
theorem permanent_boredom_undecidable :
    ¬ ComputablePred (fun p : ℕ × ℕ => ∀ t, p.1 ≤ t → KcFuel t p.2 = KcFuel p.1 p.2) :=
  fun h => Kc_not_computable
    ((generic_modulus_iff_computable Kc KcFuel KcFuel_computable KcFuel_antitone
      KcFuel_eventually_eq).2.mp h)

/-- Thin (`push Not` plus antitone): "not yet permanent" has a finite witness,
    a later fuel with a strictly smaller index. -/
theorem not_permanent_iff_witness (s x : ℕ) :
    (¬ ∀ t, s ≤ t → KcFuel t x = KcFuel s x) ↔ ∃ t, s ≤ t ∧ KcFuel t x < KcFuel s x := by
  constructor
  · intro h
    push Not at h
    obtain ⟨t, ht, hne⟩ := h
    exact ⟨t, ht, lt_of_le_of_ne (KcFuel_antitone x ht) hne⟩
  · rintro ⟨t, ht, hlt⟩ h
    exact absurd (h t ht) (Nat.ne_of_lt hlt)

/-- Thin supporting lemma: permanence at fuel `s` is exactly "the least index
    has been found", `KcFuel s x = Kc x`. This is the lemma that exposes the
    permanence predicate as `Kc` in disguise. -/
theorem permanent_iff_eq_Kc (s x : ℕ) :
    (∀ t, s ≤ t → KcFuel t x = KcFuel s x) ↔ KcFuel s x = Kc x := by
  obtain ⟨T, hT⟩ := KcFuel_eventually_eq x
  constructor
  · intro h
    rw [← h (max s T) (le_max_left _ _), hT _ (le_max_right _ _)]
  · intro h t ht
    exact le_antisymm (KcFuel_antitone x ht) (by rw [h]; exact Kc_le_KcFuel t x)

/-- **"Not yet permanent" is recursively enumerable**: search for a later fuel
    with a strictly smaller index. -/
theorem not_permanent_re :
    REPred (fun p : ℕ × ℕ => ¬ ∀ t, p.1 ≤ t → KcFuel t p.2 = KcFuel p.1 p.2) := by
  have hdec : Computable₂ (fun (p : ℕ × ℕ) (k : ℕ) =>
      decide (KcFuel (p.1 + k) p.2 < KcFuel p.1 p.2)) := by
    have h1 : Computable (fun q : (ℕ × ℕ) × ℕ => KcFuel (q.1.1 + q.2) q.1.2) :=
      KcFuel_computable.comp
        (Primrec.nat_add.to_comp.comp (Computable.fst.comp Computable.fst) Computable.snd)
        (Computable.snd.comp Computable.fst)
    have h2 : Computable (fun q : (ℕ × ℕ) × ℕ => KcFuel q.1.1 q.1.2) :=
      KcFuel_computable.comp (Computable.fst.comp Computable.fst)
        (Computable.snd.comp Computable.fst)
    obtain ⟨inst, hlt⟩ := Primrec.nat_lt
    exact (hlt.to_comp.comp (h1.pair h2)).of_eq (fun q => by simp)
  have hp : Partrec (fun p : ℕ × ℕ =>
      Nat.rfind (fun k => (Part.some (decide (KcFuel (p.1 + k) p.2 < KcFuel p.1 p.2)) : Part Bool))) :=
    Partrec.rfind hdec.partrec₂
  refine hp.dom_re.of_eq (fun p => ?_)
  refine Nat.rfind_dom.trans ?_
  rw [not_permanent_iff_witness]
  constructor
  · rintro ⟨k, hk, _⟩
    exact ⟨p.1 + k, Nat.le_add_right _ _, by simpa using hk⟩
  · rintro ⟨t, ht, hlt⟩
    refine ⟨t - p.1, ?_, fun _ => trivial⟩
    have : p.1 + (t - p.1) = t := by omega
    simpa [this] using hlt

/-- **Permanence is not even recursively enumerable**, uniformly in
    (fuel, datum): no single procedure CONFIRMS, for all pairs, that the
    fuel-bounded search has finished, although the negation is r.e.
    (`not_permanent_re`) and each single datum is decidable
    (`permanent_decidable_per_datum`). Still the uncomputability of `Kc`
    restated, via `permanent_boredom_undecidable`. -/
theorem permanent_not_re :
    ¬ REPred (fun p : ℕ × ℕ => ∀ t, p.1 ≤ t → KcFuel t p.2 = KcFuel p.1 p.2) :=
  fun h => permanent_boredom_undecidable
    (ComputablePred.computable_iff_re_compl_re'.2 ⟨h, not_permanent_re⟩)

/-- Thin (caveat on the quantifier order): for each SINGLE datum permanence is
    decidable (the decider hard-codes `Kc x`). The undecidability above is
    uniform in the datum only: no one algorithm works for all data. -/
theorem permanent_decidable_per_datum (x : ℕ) :
    ComputablePred (fun s : ℕ => ∀ t, s ≤ t → KcFuel t x = KcFuel s x) := by
  have h0 : ComputablePred (fun s : ℕ => KcFuel s x = Kc x) := by
    refine ComputablePred.computable_iff.mpr ⟨fun s => decide (KcFuel s x = Kc x), ?_, ?_⟩
    · have h1 : Computable (fun s : ℕ => KcFuel s x) :=
        KcFuel_computable.comp Computable.id (Computable.const x)
      exact Primrec.eq.decide.to_comp.comp h1 (Computable.const (Kc x))
    · funext s; simp
  exact h0.of_eq (fun s => (permanent_iff_eq_Kc s x).symm)

/-- Control: the generic lemma is not an iff between two falsehoods. For the
    constant approximation of the zero function all three sides hold. -/
example :
    (∃ B : ℕ → ℕ, Computable B ∧
      ∀ x t, B x ≤ t → (fun _ _ : ℕ => 0) t x = (fun _ _ : ℕ => 0) (B x) x) ∧
    ComputablePred (fun p : ℕ × ℕ =>
      ∀ t, p.1 ≤ t → (fun _ _ : ℕ => 0) t p.2 = (fun _ _ : ℕ => 0) p.1 p.2) := by
  have hg : Computable₂ (fun _ _ : ℕ => 0) := Computable.const 0
  have h := generic_modulus_iff_computable (fun _ => 0) (fun _ _ => 0) hg
    (fun _ _ _ _ => le_rfl) (fun _ => ⟨0, fun _ _ => rfl⟩)
  exact ⟨h.1.mpr (Computable.const 0), h.2.mpr (Computable.const 0)⟩

/-- **Bit units: permanence of the bit length is undecidable too.** The same
    corollary with `bitLen` applied, from `bitLen_Kc_not_computable` through
    the generic lemma. -/
theorem permanent_boredom_undecidable_bits :
    ¬ ComputablePred (fun p : ℕ × ℕ =>
      ∀ t, p.1 ≤ t → bitLen (KcFuel t p.2) = bitLen (KcFuel p.1 p.2)) := by
  intro h
  have hg : Computable₂ (fun t x => bitLen (KcFuel t x)) :=
    bitLen_computable.comp KcFuel_computable
  refine bitLen_Kc_not_computable
    ((generic_modulus_iff_computable (fun x => bitLen (Kc x)) (fun t x => bitLen (KcFuel t x)) hg
      (fun x _ _ hst => bitLen_mono (KcFuel_antitone x hst)) (fun x => ?_)).2.mp h)
  obtain ⟨T, hT⟩ := KcFuel_eventually_eq x
  exact ⟨T, fun t ht => by change bitLen (KcFuel t x) = bitLen (Kc x); rw [hT t ht]⟩

/-- **`Kc` is uncomputable along every infinite computable family of distinct
    data.** For computable injective `f`, `n ↦ Kc (f n)` is not computable:
    composing a code for `f` with the least-index program for `n` prints
    `f n`, so `Kc (f n)` is below a computable function of `Kc n`, and
    `no_computable_injection_below_slack` applies. -/
theorem Kc_comp_not_computable (f : ℕ → ℕ) (hf : Computable f) (hinj : Function.Injective f) :
    ¬ Computable (fun n => Kc (f n)) := by
  intro hK
  obtain ⟨cf, hcf⟩ := Code.exists_code.mp (Partrec.nat_iff.mp hf)
  refine no_computable_injection_below_slack
    (fun k => encode (Code.comp cf (ofNat Code k))) _ ?_ hK
    (fun a b hab => hinj (Kc_injective hab)) (fun n => Kc_le_of_mem ?_)
  · exact Computable.encode.comp
      (primrec₂_comp.to_comp.comp (Computable.const cf) (Computable.ofNat Code))
  · have h := Part.eq_some_iff.mpr (Kc_spec n)
    simp only [eval, h, hcf]
    change f n ∈ (Part.some n).bind (fun x => Part.some (f x))
    exact Part.mem_bind (Part.mem_some n) (Part.mem_some (f n))

/-- **No computable boredom time along any infinite computable family.** The
    case `f = id` is `no_computable_boredom_time`; a computable guess cannot
    be right on any infinite computably listed family of distinct data. Again
    `Kc`'s uncomputability restated (through `Kc_comp_not_computable`). -/
theorem no_computable_boredom_time_on_any_family (f : ℕ → ℕ) (hf : Computable f)
    (hinj : Function.Injective f) :
    ¬ ∃ B : ℕ → ℕ, Computable B ∧ ∀ n t, B n ≤ t → KcFuel t (f n) = KcFuel (B n) (f n) := by
  rintro ⟨B, hB, hstab⟩
  apply Kc_comp_not_computable f hf hinj
  refine (KcFuel_computable.comp hB hf).of_eq (fun n => ?_)
  obtain ⟨T, hT⟩ := KcFuel_eventually_eq (f n)
  have h1 := hstab n (max T (B n)) (le_max_right _ _)
  have h2 := hT (max T (B n)) (le_max_left _ _)
  rw [← h1, h2]

/-! ### Interest, patience, and what "bored" does not mean -/

/-- Instantaneous interest of datum `x` at fuel `t`: the drop of the
    fuel-bounded INDEX between `t` and `t + 1`, counted as a saving, so it is
    never negative (truncated subtraction, exact because `KcFuel` is
    non-increasing in the fuel). Index units, not bits. This is the designer's
    discrete progress reading of the paper's interestingness (Section 3.4)
    for this one exhaustive observer, not the paper's own definition.
    `interest t x = 0` means "no progress at this unit of fuel", NOT "no
    progress ever" (`plateau_before_progress`). -/
def interest (t x : ℕ) : ℕ := KcFuel t x - KcFuel (t + 1) x

/-- **No computable patience.** For every computable waiting rule `w s x`
    there are a fuel `s` and a datum `x` such that the index does not move on
    the whole window `[s, s + w s x]` (`plateau_of_endpoints`) and nevertheless
    drops later. So no computable amount of progress-free experience certifies
    permanence. Derived from `permanent_boredom_undecidable`, hence from
    `Kc_not_computable`; for the exhaustive fuel-bounded observer only. The
    paper does not state this; the phrase it comes nearest to is Section 3.6's
    "will apparently remain so, given the experience so far". -/
theorem no_computable_patience (w : ℕ → ℕ → ℕ) (hw : Computable₂ w) :
    ∃ s x, KcFuel (s + w s x) x = KcFuel s x ∧ ∃ t, s ≤ t ∧ KcFuel t x < KcFuel s x := by
  by_contra hcon
  push Not at hcon
  apply permanent_boredom_undecidable
  have h0 : ComputablePred (fun p : ℕ × ℕ => KcFuel (p.1 + w p.1 p.2) p.2 = KcFuel p.1 p.2) := by
    refine ComputablePred.computable_iff.mpr
      ⟨fun p => decide (KcFuel (p.1 + w p.1 p.2) p.2 = KcFuel p.1 p.2), ?_, ?_⟩
    · have h1 : Computable (fun p : ℕ × ℕ => KcFuel (p.1 + w p.1 p.2) p.2) :=
        KcFuel_computable.comp (Primrec.nat_add.to_comp.comp Computable.fst hw) Computable.snd
      have h2 : Computable (fun p : ℕ × ℕ => KcFuel p.1 p.2) := KcFuel_computable
      exact Primrec.eq.decide.to_comp.comp h1 h2
    · funext p; simp
  refine h0.of_eq (fun p => ?_)
  constructor
  · intro hi t ht
    exact le_antisymm (KcFuel_antitone p.2 ht) (hcon p.1 p.2 hi t ht)
  · intro hperm
    exact hperm _ (Nat.le_add_right _ _)

/-- Bookkeeping: equal endpoints force a plateau on the whole window (antitone). -/
theorem plateau_of_endpoints (s k x : ℕ) (h : KcFuel (s + k) x = KcFuel s x) :
    ∀ t, s ≤ t → t ≤ s + k → KcFuel t x = KcFuel s x := by
  intro t h1 h2
  have a := KcFuel_antitone x h1
  have b := KcFuel_antitone x h2
  simp only at a b
  omega

/-- Thin (the case `w = 1` of `no_computable_patience`): zero instantaneous
    interest now, progress later. With interest read as a one-step drop, the
    paper's Section 3.4 sentence "As long as this process is not over the data
    remains interesting and rewarding" therefore does not hold literally in
    this model. That is a limit of the model's reading, not a fault of the
    paper. -/
theorem plateau_before_progress :
    ∃ s x, interest s x = 0 ∧ ∃ t, s ≤ t ∧ KcFuel t x < KcFuel s x := by
  obtain ⟨s, x, h, ht⟩ := no_computable_patience (fun _ _ => 1) (Computable.const 1)
  exact ⟨s, x, by simp [interest, h], ht⟩

/-- Bookkeeping: no interest from fuel `c` on means the index is frozen from `c` on. -/
theorem frozen_of_no_interest (c x : ℕ) (h : ∀ t, c ≤ t → interest t x = 0) :
    ∀ t, c ≤ t → KcFuel t x = KcFuel c x := by
  intro t ht
  induction t, ht using Nat.le_induction with
  | base => rfl
  | succ t ht ih =>
    have h0 := h t ht
    have h1 : KcFuel (t + 1) x ≤ KcFuel t x := KcFuel_antitone x (Nat.le_succ t)
    simp only [interest] at h0
    omega

/-- Thin (non-degeneracy, from `no_computable_boredom_time` with a constant
    bound): for every fuel `c` some datum is strictly interesting at some fuel
    `t ≥ c`. The dynamics is not just the jump off the fallback at `t = 0`. -/
-- degenerate-by-design: the constant `fun _ => c` is the bound fed to
-- `no_computable_boredom_time` inside a proof by contradiction, not the
-- witness of this theorem's existential (which comes from `by_contra`).
theorem late_interest (c : ℕ) : ∃ x t, c ≤ t ∧ 0 < interest t x := by
  by_contra hcon
  push Not at hcon
  apply no_computable_boredom_time
  refine ⟨fun _ => c, Computable.const c, fun x t ht => ?_⟩
  exact frozen_of_no_interest c x (fun t ht => Nat.le_zero.mp (hcon x t ht)) t ht

/-! ## Part C — charging the fuel makes the cost computable -/

/-- Fuel-aware cost at fuel `t`: bit length of the best index found with fuel
    `t`, plus the bit length of `t`. A Levin-style stand-in for the long
    version's eq. (4), `l(p) + log τ`, with `evaln` FUEL in place of running
    time; it is not Levin's `Kt`. The fallback constant code, selected at
    `t = 0`, is charged zero fuel bits. -/
def fuelCost (t x : ℕ) : ℕ := bitLen (KcFuel t x) + bitLen t

/-- Running minimum of `fuelCost · x` over fuels `0..n`. -/
def fuelCostMin (n x : ℕ) : ℕ :=
  Nat.rec (motive := fun _ => ℕ) (fuelCost 0 x) (fun y ih => min ih (fuelCost (y + 1) x)) n

/-- **The fuel-aware complexity**: the running minimum of the fuel-aware cost
    up to the computable horizon `2 ^ (fuelCost 0 x + 1)`. The definition is a
    bounded search, so its computability is by construction; that it is the
    minimum over ALL fuels is the theorem (`KT_le`, `KT_attained`,
    `KT_isLeast`). The symbol follows the scoping pass; it is the fuel
    analogue, not Levin's `Kt` itself. -/
def KT (x : ℕ) : ℕ := fuelCostMin (2 ^ (fuelCost 0 x + 1)) x

/-- Bookkeeping: the running minimum is below every cost in its range. -/
theorem fuelCostMin_le (n x t : ℕ) (ht : t ≤ n) : fuelCostMin n x ≤ fuelCost t x := by
  induction n with
  | zero =>
    have : t = 0 := by omega
    subst this
    exact le_rfl
  | succ n ih =>
    change min (fuelCostMin n x) (fuelCost (n + 1) x) ≤ fuelCost t x
    rcases Nat.lt_or_ge t (n + 1) with h | h
    · exact le_trans (min_le_left _ _) (ih (by omega))
    · have : t = n + 1 := by omega
      subst this
      exact min_le_right _ _

/-- Bookkeeping: the running minimum is attained in its range. -/
theorem fuelCostMin_attained (n x : ℕ) : ∃ t, t ≤ n ∧ fuelCostMin n x = fuelCost t x := by
  induction n with
  | zero => exact ⟨0, le_refl 0, rfl⟩
  | succ n ih =>
    obtain ⟨t, ht, he⟩ := ih
    change ∃ t, t ≤ n + 1 ∧ min (fuelCostMin n x) (fuelCost (n + 1) x) = fuelCost t x
    rcases le_total (fuelCostMin n x) (fuelCost (n + 1) x) with h | h
    · exact ⟨t, by omega, by rw [min_eq_left h, he]⟩
    · exact ⟨n + 1, le_refl _, by rw [min_eq_right h]⟩

/-- Bookkeeping: a fuel beyond the horizon `2 ^ (B + 1)` costs more than `B`
    in its own bits alone. -/
theorem bitLen_gt_of_horizon_lt (B t : ℕ) (h : 2 ^ (B + 1) < t) : B < bitLen t := by
  unfold bitLen
  have h1 : 2 ^ (B + 1) ≤ t + 1 := by omega
  have h2 : B + 1 ≤ Nat.log 2 (t + 1) := Nat.le_log_of_pow_le (by omega) h1
  omega

/-- **`KT` is a lower bound on the fuel-aware cost at EVERY fuel**: a fuel
    whose own bit length exceeds the cost at fuel `0` can never win, so the
    bounded search in the definition loses nothing. This is the statement
    that carries Part C; `KT_computable` alone is by construction. -/
theorem KT_le (x t : ℕ) : KT x ≤ fuelCost t x := by
  unfold KT
  rcases Nat.lt_or_ge (2 ^ (fuelCost 0 x + 1)) t with h | h
  · have h0 : fuelCostMin (2 ^ (fuelCost 0 x + 1)) x ≤ fuelCost 0 x :=
      fuelCostMin_le _ x 0 (Nat.zero_le _)
    have h1 : fuelCost 0 x < bitLen t := bitLen_gt_of_horizon_lt _ t h
    have h2 : bitLen t ≤ fuelCost t x := by unfold fuelCost; omega
    omega
  · exact fuelCostMin_le _ x t h

/-- Thin: the minimum is attained, so `KT x` is a genuine minimum over fuels. -/
theorem KT_attained (x : ℕ) : ∃ t, KT x = fuelCost t x := by
  obtain ⟨t, -, he⟩ := fuelCostMin_attained (2 ^ (fuelCost 0 x + 1)) x
  exact ⟨t, he⟩

/-- Thin (`KT_le` and `KT_attained` in one statement): `KT x` is the least
    element of the set of fuel-aware costs over ALL fuels. Least elements are
    unique (`IsLeast.unique`), so this pins `KT x` down independently of the
    bounded search in its definition. -/
theorem KT_isLeast (x : ℕ) : IsLeast (Set.range (fun t => fuelCost t x)) (KT x) := by
  refine ⟨?_, ?_⟩
  · obtain ⟨t, ht⟩ := KT_attained x
    exact ⟨t, ht.symm⟩
  · rintro _ ⟨t, rfl⟩
    exact KT_le x t

/-- Thin (pair form): every (program index, fuel) pair that prints `x` costs
    at least `KT x` in bits of the index plus bits of the fuel. -/
theorem KT_le_pair (x e t : ℕ) (h : evaln t (ofNat Code e) 0 = some x) :
    KT x ≤ bitLen e + bitLen t := by
  have h1 : KcFuel t x ≤ e := KcFuel_le_of t x e (Or.inl h)
  have h2 : bitLen (KcFuel t x) ≤ bitLen e := bitLen_mono h1
  have h3 := KT_le x t
  unfold fuelCost at h3
  omega

/-- Bookkeeping: the fuel-aware cost is computable in (fuel, datum). -/
theorem fuelCost_computable : Computable₂ fuelCost := by
  have h1 : Computable (fun p : ℕ × ℕ => bitLen (KcFuel p.1 p.2)) :=
    bitLen_computable.comp KcFuel_computable
  have h2 : Computable (fun p : ℕ × ℕ => bitLen p.1) := bitLen_computable.comp Computable.fst
  exact (Primrec.nat_add.to_comp.comp h1 h2).of_eq (fun p => rfl)

/-- Bookkeeping: the running minimum is computable in (horizon, datum). -/
theorem fuelCostMin_computable : Computable₂ fuelCostMin := by
  have hg : Computable (fun p : ℕ × ℕ => fuelCost 0 p.2) :=
    fuelCost_computable.comp (Computable.const 0) Computable.snd
  have hh : Computable₂ (fun (p : ℕ × ℕ) (q : ℕ × ℕ) => min q.2 (fuelCost (q.1 + 1) p.2)) := by
    have a1 : Computable (fun r : (ℕ × ℕ) × (ℕ × ℕ) => r.2.2) :=
      Computable.snd.comp Computable.snd
    have a2 : Computable (fun r : (ℕ × ℕ) × (ℕ × ℕ) => fuelCost (r.2.1 + 1) r.1.2) :=
      fuelCost_computable.comp
        (Computable.succ.comp (Computable.fst.comp Computable.snd))
        (Computable.snd.comp Computable.fst)
    exact (Primrec.nat_min.to_comp.comp a1 a2).of_eq (fun r => rfl)
  have := Computable.nat_rec (f := fun p : ℕ × ℕ => p.1) (g := fun p : ℕ × ℕ => fuelCost 0 p.2)
    (h := fun (p : ℕ × ℕ) (q : ℕ × ℕ) => min q.2 (fuelCost (q.1 + 1) p.2))
    Computable.fst hg hh
  exact this.of_eq (fun p => rfl)

/-- Thin by construction: `KT` is computable, because it is DEFINED as a
    bounded search over a computable cost. On its own this says nothing about
    the minimum over all fuels; that is `KT_le` / `KT_isLeast`, and the two
    together are `min_fuelCost_computable`. -/
theorem KT_computable : Computable KT := by
  have hB : Computable (fun x : ℕ => 2 ^ (fuelCost 0 x + 1)) :=
    primrec_two_pow.to_comp.comp
      (Computable.succ.comp (fuelCost_computable.comp (Computable.const 0) Computable.id))
  exact (fuelCostMin_computable.comp hB Computable.id).of_eq (fun x => rfl)

/-- **The least fuel-charged cost is computable**, in contrast with
    `Kc_not_computable`: some computable function returns, for every datum,
    the least value of `fuelCost t x` over ALL fuels `t`. Stated without the
    definition of `KT`, which is the witness; the function is unique
    (`IsLeast.unique`). A classical fact in Levin's setting (not consulted at
    source), new only to this tree. Caveats: the resource is `evaln` fuel,
    not running time; "bits" is `bitLen` of a `Code` index; the fallback
    constant code is charged zero fuel bits, and a fallback-free version was
    not compiled; non-degeneracy is kernel-checked at one datum only
    (`KT_one_lt_fuelCost_zero`). -/
theorem min_fuelCost_computable :
    ∃ K : ℕ → ℕ, Computable K ∧ ∀ x, IsLeast (Set.range (fun t => fuelCost t x)) (K x) :=
  ⟨KT, KT_computable, KT_isLeast⟩

/-- Thin (three earlier facts in one statement): the fuel-aware minimum is
    computable, the limit index `Kc` is not, and the limit's bit length is
    never above the cost at any fuel. -/
theorem fuel_aware_computable_limit_not :
    Computable KT ∧ ¬ Computable Kc ∧ ∀ x t, bitLen (Kc x) ≤ fuelCost t x := by
  refine ⟨KT_computable, Kc_not_computable, fun x t => ?_⟩
  have := bitLen_mono (Kc_le_KcFuel t x)
  unfold fuelCost
  omega

/-- Thin (sanity value): at fuel `0` the cost is the bit length of the
    fallback constant code, with zero bits charged for the fuel. -/
theorem fuelCost_zero (x : ℕ) : fuelCost 0 x = bitLen (encode (Code.const x)) := by
  unfold fuelCost
  rw [KcFuel_zero]
  simp [bitLen]

/-- Thin (one-point non-degeneracy): at the datum `1` the fuel-aware minimum
    is strictly below the cost of the fallback, so `KT` is not just the
    fallback's bit length. One datum only. -/
theorem KT_one_lt_fuelCost_zero : KT 1 < fuelCost 0 1 := by
  have h1 : KcFuel 1 1 ≤ 1 := KcFuel_le_of 1 1 1 (Or.inl (by
    have : ofNat Code 1 = Code.succ := by rw [← ofNat_encode Code.succ]; rfl
    rw [this]; simp [evaln]))
  have h2 : bitLen (KcFuel 1 1) ≤ bitLen 1 := bitLen_mono h1
  have h3 : bitLen 1 = 1 := by decide
  have h4 := KT_le 1 1
  have h5 : fuelCost 0 1 = 3 := by
    rw [fuelCost_zero]
    have : encode (Code.const 1) = 14 := by decide
    rw [this]; decide
  unfold fuelCost at h4
  omega

/-! ## Part D — bridge to the in-tree `kolmogorovComplexity`, and two warnings -/

/-- An injective coding of ℕ data as byte strings (unary). -/
def dataOf (n : ℕ) : List UInt8 := List.replicate n 0

/-- Bookkeeping: the unary coding is injective. -/
theorem dataOf_injective : Function.Injective dataOf := by
  intro a b h
  have := congrArg List.length h
  simpa [dataOf] using this

/-- Mathlib's partial recursive codes on input `0`, packaged as an in-tree
    `UniversalInterpreter` with unary output. -/
noncomputable def codeInterp : UniversalInterpreter where
  eval := fun p => open Classical in
    if h : (eval (ofNat Code p) 0).Dom then some (dataOf ((eval (ofNat Code p) 0).get h)) else none

/-- Thin supporting lemma: `codeInterp` prints `dataOf x` exactly when the
    code prints `x`. -/
theorem codeInterp_eval_iff (p x : ℕ) :
    codeInterp.eval p = some (dataOf x) ↔ x ∈ eval (ofNat Code p) 0 := by
  unfold codeInterp
  simp only
  constructor
  · intro h
    by_cases hd : (eval (ofNat Code p) 0).Dom
    · rw [dif_pos hd] at h
      have := dataOf_injective (Option.some.inj h)
      exact this ▸ Part.get_mem hd
    · rw [dif_neg hd] at h; exact absurd h (by simp)
  · intro h
    have hd : (eval (ofNat Code p) 0).Dom := Part.dom_iff_mem.mpr ⟨x, h⟩
    rw [dif_pos hd]
    exact congrArg (fun n => some (dataOf n)) (Part.get_eq_of_mem h hd)

/-- Thin (bridge identity, plumbing): on the unary image the in-tree
    `kolmogorovComplexity` of `codeInterp` is `Kc`. -/
theorem kolmogorovComplexity_codeInterp (x : ℕ) :
    kolmogorovComplexity codeInterp (dataOf x) = Kc x := by
  have hex : ∃ p, codeInterp.eval p = some (dataOf x) :=
    ⟨Kc x, (codeInterp_eval_iff _ _).mpr (Kc_spec x)⟩
  unfold kolmogorovComplexity
  rw [dif_pos hex]
  apply le_antisymm
  · exact Nat.find_min' hex ((codeInterp_eval_iff _ _).mpr (Kc_spec x))
  · exact Kc_le_of_mem_ofNat ((codeInterp_eval_iff _ _).mp (Nat.find_spec hex))

/-- **Every in-tree interpreter that computably simulates `Code` has
    uncomputable complexity.** If `s` is computable, `d` is an injective data
    coding, and `U.eval (s e) = some (d x)` whenever code `e` prints `x`, then
    `x ↦ kolmogorovComplexity U (d x)` is not computable. The simulation
    hypothesis is genuine and satisfiable (`codeInterp`, `s = id`); the
    in-tree `UniversalInterpreter` structure carries no such field, so it has
    to be assumed. Stated on `ℕ → ℕ` through the coding `d`, because the tree
    has no `Primcodable (List UInt8)` instance and `Computable` cannot be
    stated on byte strings directly; sizes are program indices of `U`, so the
    complexity is the least-index complexity of `U`, and no additive
    optimality of `U` or of the `Code` numbering is assumed or shown; no
    running time or fuel enters. -/
theorem K_not_computable_of_simulates (U : UniversalInterpreter)
    (d : ℕ → List UInt8) (hd : Function.Injective d)
    (s : ℕ → ℕ) (hs : Computable s)
    (hsim : ∀ e x, x ∈ eval (ofNat Code e) 0 → U.eval (s e) = some (d x)) :
    ¬ Computable (fun x : ℕ => kolmogorovComplexity U (d x)) := by
  intro hK
  have hex : ∀ x, ∃ p, U.eval p = some (d x) := fun x => ⟨s (Kc x), hsim _ _ (Kc_spec x)⟩
  have hκspec : ∀ x, U.eval (kolmogorovComplexity U (d x)) = some (d x) := by
    intro x
    unfold kolmogorovComplexity
    rw [dif_pos (hex x)]
    exact Nat.find_spec (hex x)
  have hκle : ∀ x, kolmogorovComplexity U (d x) ≤ s (Kc x) := by
    intro x
    unfold kolmogorovComplexity
    rw [dif_pos (hex x)]
    exact Nat.find_min' (hex x) (hsim _ _ (Kc_spec x))
  refine no_computable_injection_below_slack s _ hs hK (fun x y hxy => ?_) hκle
  have hx := hκspec x
  rw [hxy] at hx
  exact hd (Option.some.inj (hx.symm.trans (hκspec y)))

/-- Thin (the instance `U = codeInterp`, `d = dataOf`, `s = id`; unary strings
    only): the in-tree complexity at one concrete interpreter is not
    computable on the unary image. By `kolmogorovComplexity_codeInterp` this
    is literally `Kc_not_computable`. -/
theorem kolmogorovComplexity_codeInterp_not_computable :
    ¬ Computable (fun x : ℕ => kolmogorovComplexity codeInterp (dataOf x)) :=
  K_not_computable_of_simulates codeInterp dataOf dataOf_injective id Computable.id
    (fun e x h => (codeInterp_eval_iff e x).mpr h)

/-- Bookkeeping: `codeInterp` only ever outputs unary strings. -/
theorem codeInterp_range (p : ℕ) (s : List UInt8) (h : codeInterp.eval p = some s) :
    ∃ n, s = dataOf n := by
  unfold codeInterp at h
  simp only at h
  by_cases hd : (eval (ofNat Code p) 0).Dom
  · rw [dif_pos hd] at h; exact ⟨_, (Option.some.inj h).symm⟩
  · rw [dif_neg hd] at h; exact absurd h (by simp)

/-- Thin (kernel-checked warning): off the unary image the in-tree
    `kolmogorovComplexity` of `codeInterp` is `0`, the junk `else` branch of
    its definition. The bridge above says nothing about such strings. -/
theorem K_codeInterp_off_image (s : List UInt8) (hs : ∀ n, s ≠ dataOf n) :
    kolmogorovComplexity codeInterp s = 0 := by
  have hneg : ¬ ∃ p, codeInterp.eval p = some s := by
    rintro ⟨p, hp⟩
    obtain ⟨n, hn⟩ := codeInterp_range p s hp
    exact hs n hn
  unfold kolmogorovComplexity
  rw [dif_neg hneg]

/-- The "print your own index in unary" interpreter: a legal in-tree
    `UniversalInterpreter` that is not universal in any sense. -/
def idInterp : UniversalInterpreter where
  eval := fun p => some (dataOf p)

/-- Bookkeeping: the complexity of `dataOf x` at `idInterp` is `x`. -/
theorem K_idInterp (x : ℕ) : kolmogorovComplexity idInterp (dataOf x) = x := by
  have hex : ∃ p, idInterp.eval p = some (dataOf x) := ⟨x, rfl⟩
  unfold kolmogorovComplexity
  rw [dif_pos hex]
  have hspec : idInterp.eval (Nat.find hex) = some (dataOf x) := Nat.find_spec hex
  exact dataOf_injective (Option.some.inj hspec)

/-- Thin (counter-model): at `idInterp` the in-tree complexity IS computable. -/
theorem K_idInterp_computable :
    Computable (fun x : ℕ => kolmogorovComplexity idInterp (dataOf x)) :=
  Computable.id.of_eq (fun x => (K_idInterp x).symm)

/-- Thin (kernel-checked warning): "for every in-tree `UniversalInterpreter`
    the complexity is uncomputable" is FALSE (here on unary strings, through
    `dataOf`), because the structure has no universality field: `idInterp`
    is a counter-model. Uncomputability needs a hypothesis such as the
    simulation in `K_not_computable_of_simulates`. -/
theorem general_interpreter_mutant_false :
    ¬ ∀ U : UniversalInterpreter,
        ¬ Computable (fun x : ℕ => kolmogorovComplexity U (dataOf x)) :=
  fun h => h idInterp K_idInterp_computable

/-! ## Inline tests (CLAUDE.md principle 6) -/

/-- `bitLen` enumerates binary strings in length-lexicographic order. -/
example : (List.range 8).map bitLen = [0, 1, 1, 2, 2, 2, 2, 3] := by decide

/-- Concrete instance (`k = 0`): no computable finder returns, for every
    datum, a program of minimal bit length. -/
example : ¬ ∃ g : ℕ → ℕ, Computable g ∧
    ∀ x, x ∈ eval (ofNat Code (g x)) 0 ∧ bitLen (g x) ≤ bitLen (Kc x) := by
  simpa using no_computable_finder_up_to_additive_bits 0

/-- Concrete instance (`t n = 2 * n + 1`): no computable finder stays within
    a factor two of the least index. -/
example : ¬ ∃ g : ℕ → ℕ, Computable g ∧
    ∀ x, x ∈ eval (ofNat Code (g x)) 0 ∧ g x ≤ 2 * Kc x + 1 :=
  no_computable_finder_up_to_computable_slack (fun n => 2 * n + 1)
    ((Primrec.nat_add.comp (Primrec.nat_mul.comp (Primrec.const 2) Primrec.id)
      (Primrec.const 1)).to_comp.of_eq (fun _ => rfl))

/-- Concrete instance: a progress-free window of 100 units of fuel certifies
    nothing; some datum sits still that long and improves afterwards. -/
example : ∃ s x, KcFuel (s + 100) x = KcFuel s x ∧ ∃ t, s ≤ t ∧ KcFuel t x < KcFuel s x :=
  no_computable_patience (fun _ _ => 100) (Computable.const 100)

/-- Concrete instance: along the even numbers no computable boredom time exists. -/
example : ¬ ∃ B : ℕ → ℕ, Computable B ∧
    ∀ n t, B n ≤ t → KcFuel t (2 * n) = KcFuel (B n) (2 * n) :=
  no_computable_boredom_time_on_any_family (fun n => 2 * n)
    ((Primrec.nat_mul.comp (Primrec.const 2) Primrec.id).to_comp.of_eq (fun _ => rfl))
    (fun a b h => by simpa using h)

/-- Control for the family theorem: without injectivity a computable boredom
    time exists (the constant family at the datum `0`). -/
example : ∃ f : ℕ → ℕ, Computable f ∧ ∃ B : ℕ → ℕ, Computable B ∧
    ∀ n t, B n ≤ t → KcFuel t (f n) = KcFuel (B n) (f n) := by
  have hz : ∀ t, KcFuel t 0 = 0 := fun t => by
    have h1 : KcFuel t 0 ≤ KcFuel 0 0 := KcFuel_antitone 0 (Nat.zero_le t)
    have h2 : KcFuel 0 0 = 0 := by rw [KcFuel_zero]; rfl
    omega
  exact ⟨fun _ => 0, Computable.const 0, fun _ => 0, Computable.const 0,
    fun _ t _ => by rw [hz t, hz 0]⟩

/-- Concrete values at the datum `1`: the fallback costs 3 bits at fuel 0,
    while the program `Code.succ` (index 1) with fuel 1 costs at most
    1 + 1 = 2, so the minimum is strictly below the fallback. -/
example : fuelCost 0 1 = 3 := by
  rw [fuelCost_zero]
  have : encode (Code.const 1) = 14 := by decide
  rw [this]; decide
example : KT 1 < fuelCost 0 1 := KT_one_lt_fuelCost_zero

/-- Concrete value at the trivial datum: the least fuel-charged cost of `0`
    is `0` (program `0` is `Code.zero`, which is also the fallback, at fuel
    `0`). -/
example : IsLeast (Set.range (fun t => fuelCost t 0)) 0 := by
  have h0 : fuelCost 0 0 = 0 := by rw [fuelCost_zero]; decide
  have hle : KT 0 ≤ fuelCost 0 0 := KT_le 0 0
  have h : KT 0 = 0 := by omega
  have hl := KT_isLeast 0
  rwa [h] at hl

/-- Concrete instance of the bridge: the unary string of length `0` has
    in-tree complexity `Kc 0 = 0` at `codeInterp`. -/
example : kolmogorovComplexity codeInterp (dataOf 0) = 0 := by
  rw [kolmogorovComplexity_codeInterp, Kc_zero]

/-- Concrete instance of the warning: the byte string `[1]` is off the unary
    image and gets the junk value `0`, the same value as the empty string. -/
example : kolmogorovComplexity codeInterp [1] = 0 := by
  apply K_codeInterp_off_image
  intro n h
  cases n with
  | zero => simp [dataOf] at h
  | succ n => simp [dataOf, List.replicate_succ] at h

end PhysProof.KolmogorovUncomputable

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof.KolmogorovUncomputable
assert_no_sorry unbounded_of_injective
assert_no_sorry exists_program
assert_no_sorry Kc_spec
assert_no_sorry Kc_le_of_mem
assert_no_sorry Kc_le_of_mem_ofNat
assert_no_sorry Kc_injective
assert_no_sorry exists_Kc_gt
assert_no_sorry Kc_le_const
assert_no_sorry Kc_zero
assert_no_sorry Kc_one_pos
assert_no_sorry bitLen_mono
assert_no_sorry bitLen_le_self
assert_no_sorry exists_bitLen_Kc_gt
assert_no_sorry bitLen_Kc_is_min
assert_no_sorry primrec_two_pow
assert_no_sorry bitLen_computable
assert_no_sorry no_computable_unbounded_lower_bound
assert_no_sorry Kc_not_computable
assert_no_sorry bitLen_Kc_not_computable
assert_no_sorry runMax_ge
assert_no_sorry runMax_mono
assert_no_sorry runMax_computable
assert_no_sorry no_computable_injection_below_slack
assert_no_sorry no_computable_finder_up_to_computable_slack
assert_no_sorry no_computable_finder_up_to_additive_bits
assert_no_sorry computable_finder_exists
assert_no_sorry exists_printsWithinFuel
assert_no_sorry KcFuel_spec
assert_no_sorry KcFuel_le_of
assert_no_sorry printsWithinFuel_primrec
assert_no_sorry KcFuel_eq_findIdx
assert_no_sorry KcFuel_primrec
assert_no_sorry KcFuel_computable
assert_no_sorry KcFuel_antitone
assert_no_sorry Kc_le_KcFuel
assert_no_sorry KcFuel_eventually_eq
assert_no_sorry KcFuel_zero
assert_no_sorry unpair_right_lt
assert_no_sorry fuel_one_prints_everything
assert_no_sorry upperSemicomputable_of_computable
assert_no_sorry halting_indicator_not_upperSemicomputable
assert_no_sorry Kc_upperSemicomputable
assert_no_sorry generic_no_computable_modulus
assert_no_sorry generic_modulus_of_decidable
assert_no_sorry generic_decidable_of_limit_computable
assert_no_sorry generic_modulus_iff_computable
assert_no_sorry no_computable_boredom_time_any_observer
assert_no_sorry no_computable_boredom_time
assert_no_sorry boredom_time_exists_noncomputably
assert_no_sorry permanent_boredom_undecidable
assert_no_sorry not_permanent_iff_witness
assert_no_sorry permanent_iff_eq_Kc
assert_no_sorry not_permanent_re
assert_no_sorry permanent_not_re
assert_no_sorry permanent_decidable_per_datum
assert_no_sorry permanent_boredom_undecidable_bits
assert_no_sorry Kc_comp_not_computable
assert_no_sorry no_computable_boredom_time_on_any_family
assert_no_sorry no_computable_patience
assert_no_sorry plateau_of_endpoints
assert_no_sorry plateau_before_progress
assert_no_sorry frozen_of_no_interest
assert_no_sorry late_interest
assert_no_sorry fuelCostMin_le
assert_no_sorry fuelCostMin_attained
assert_no_sorry bitLen_gt_of_horizon_lt
assert_no_sorry KT_le
assert_no_sorry KT_attained
assert_no_sorry KT_isLeast
assert_no_sorry KT_le_pair
assert_no_sorry fuelCost_computable
assert_no_sorry fuelCostMin_computable
assert_no_sorry KT_computable
assert_no_sorry min_fuelCost_computable
assert_no_sorry fuel_aware_computable_limit_not
assert_no_sorry fuelCost_zero
assert_no_sorry KT_one_lt_fuelCost_zero
assert_no_sorry dataOf_injective
assert_no_sorry codeInterp_eval_iff
assert_no_sorry kolmogorovComplexity_codeInterp
assert_no_sorry K_not_computable_of_simulates
assert_no_sorry kolmogorovComplexity_codeInterp_not_computable
assert_no_sorry codeInterp_range
assert_no_sorry K_codeInterp_off_image
assert_no_sorry K_idInterp
assert_no_sorry K_idInterp_computable
assert_no_sorry general_interpreter_mutant_false
assert_pure_kernel unbounded_of_injective
assert_pure_kernel exists_program
assert_pure_kernel Kc_spec
assert_pure_kernel Kc_le_of_mem
assert_pure_kernel Kc_le_of_mem_ofNat
assert_pure_kernel Kc_injective
assert_pure_kernel exists_Kc_gt
assert_pure_kernel Kc_le_const
assert_pure_kernel Kc_zero
assert_pure_kernel Kc_one_pos
assert_pure_kernel bitLen_mono
assert_pure_kernel bitLen_le_self
assert_pure_kernel exists_bitLen_Kc_gt
assert_pure_kernel bitLen_Kc_is_min
assert_pure_kernel primrec_two_pow
assert_pure_kernel bitLen_computable
assert_pure_kernel no_computable_unbounded_lower_bound
assert_pure_kernel Kc_not_computable
assert_pure_kernel bitLen_Kc_not_computable
assert_pure_kernel runMax_ge
assert_pure_kernel runMax_mono
assert_pure_kernel runMax_computable
assert_pure_kernel no_computable_injection_below_slack
assert_pure_kernel no_computable_finder_up_to_computable_slack
assert_pure_kernel no_computable_finder_up_to_additive_bits
assert_pure_kernel computable_finder_exists
assert_pure_kernel exists_printsWithinFuel
assert_pure_kernel KcFuel_spec
assert_pure_kernel KcFuel_le_of
assert_pure_kernel printsWithinFuel_primrec
assert_pure_kernel KcFuel_eq_findIdx
assert_pure_kernel KcFuel_primrec
assert_pure_kernel KcFuel_computable
assert_pure_kernel KcFuel_antitone
assert_pure_kernel Kc_le_KcFuel
assert_pure_kernel KcFuel_eventually_eq
assert_pure_kernel KcFuel_zero
assert_pure_kernel unpair_right_lt
assert_pure_kernel fuel_one_prints_everything
assert_pure_kernel upperSemicomputable_of_computable
assert_pure_kernel halting_indicator_not_upperSemicomputable
assert_pure_kernel Kc_upperSemicomputable
assert_pure_kernel generic_no_computable_modulus
assert_pure_kernel generic_modulus_of_decidable
assert_pure_kernel generic_decidable_of_limit_computable
assert_pure_kernel generic_modulus_iff_computable
assert_pure_kernel no_computable_boredom_time_any_observer
assert_pure_kernel no_computable_boredom_time
assert_pure_kernel boredom_time_exists_noncomputably
assert_pure_kernel permanent_boredom_undecidable
assert_pure_kernel not_permanent_iff_witness
assert_pure_kernel permanent_iff_eq_Kc
assert_pure_kernel not_permanent_re
assert_pure_kernel permanent_not_re
assert_pure_kernel permanent_decidable_per_datum
assert_pure_kernel permanent_boredom_undecidable_bits
assert_pure_kernel Kc_comp_not_computable
assert_pure_kernel no_computable_boredom_time_on_any_family
assert_pure_kernel no_computable_patience
assert_pure_kernel plateau_of_endpoints
assert_pure_kernel plateau_before_progress
assert_pure_kernel frozen_of_no_interest
assert_pure_kernel late_interest
assert_pure_kernel fuelCostMin_le
assert_pure_kernel fuelCostMin_attained
assert_pure_kernel bitLen_gt_of_horizon_lt
assert_pure_kernel KT_le
assert_pure_kernel KT_attained
assert_pure_kernel KT_isLeast
assert_pure_kernel KT_le_pair
assert_pure_kernel fuelCost_computable
assert_pure_kernel fuelCostMin_computable
assert_pure_kernel KT_computable
assert_pure_kernel min_fuelCost_computable
assert_pure_kernel fuel_aware_computable_limit_not
assert_pure_kernel fuelCost_zero
assert_pure_kernel KT_one_lt_fuelCost_zero
assert_pure_kernel dataOf_injective
assert_pure_kernel codeInterp_eval_iff
assert_pure_kernel kolmogorovComplexity_codeInterp
assert_pure_kernel K_not_computable_of_simulates
assert_pure_kernel kolmogorovComplexity_codeInterp_not_computable
assert_pure_kernel codeInterp_range
assert_pure_kernel K_codeInterp_off_image
assert_pure_kernel K_idInterp
assert_pure_kernel K_idInterp_computable
assert_pure_kernel general_interpreter_mutant_false
end PhysProof.KolmogorovUncomputable
-- ============================================================
