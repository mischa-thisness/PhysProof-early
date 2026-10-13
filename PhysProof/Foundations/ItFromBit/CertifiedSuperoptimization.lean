/- @dashboard
id: certified_superoptimization
label: Certified Superoptimization
phase: 10
difficulty: easy
blocks:
blockedBy: short_gap_detector, fuel_bounded_agree_bf
witness_level: intended
domain: information_theory
desc: >-
  Executable certificate-gated selection over arbitrary candidate sequences.
  Successful outputs and nonincreasing cost survive every accepted replacement.
  Counterexamples enlarge a passing test set and eliminate the failed candidate.
  A NOT-program example separates local correct paths from unrestricted search.
  The existing 19-instruction gap detector is accepted against the 102-instruction
  detector on finite unary-encoded spectrum domains; an off-image input prevents
  unrestricted equivalence. No MCMC convergence or x86 correctness is proved.
relevance: >-
  Separates untrusted candidate exploration from a verified incumbent on the
  actual Brainfuck interpreter. Requires successful outputs, so agreement of
  two timeouts cannot certify correctness.
diffRationale: >-
  Finite decidable specifications, list induction, Finset cardinality, and the
  existing gap-detector correctness and off-image results.
ref: >-
  Schkufza, Sharma, Aiken, Stochastic Superoptimization, ASPLOS 2013, pp. 305-316;
  official errata.
url: https://theory.stanford.edu/~aiken/publications/papers/asplos13.pdf
-/

/- NARRATIVE
STOKE explores candidate programs that need not preserve semantics at each
mutation, then validates replacements. Here the candidate sequence is arbitrary:
the proof makes no assumption about how proposals are produced. An executable
finite-domain check gates changes to the incumbent, whose successful outputs
and cost bound survive the entire sequence. Counterexample refinement excludes
a failed candidate and strictly increases a previously passing test set.

The concrete application consumes PhysProof's existing interpreter and its
19-versus-102 instruction gap-detector result. Its domain is unary encodings of
the declared finite spectrum set, at an explicit common fuel budget. The oracle
always returns some output; two timeouts cannot pass it. The infinite family of
encoded inputs is supported by the existing correctness theorem, not by claiming
that one finite test set is complete. An off-image tape refutes unrestricted
equivalence. Nothing establishes machine-code correctness, runtime improvement,
minimal program size, an MCMC stationary distribution, or stochastic convergence.
-/

/- PLAIN
A workshop tries many replacement keys, including unfinished keys that do not
open the lock. It keeps the working key in a separate drawer. A replacement
enters that drawer only after it opens every lock on the declared list and has
no more teeth than the current key. Experiments may wander, but the drawer
keeps a working key. A newly discovered lock that defeats a trial key belongs
on the test list; it eliminates that key without deleting any older tests.
The theorem covers the listed locks and the chosen count of teeth. It does
not show that the list covers every possible lock or that a smaller key opens
locks faster.
confidence: 92
breaks: successful execution is represented by an explicit output rather than
  just opening a lock; the cost is a chosen numerical measure, and a finite
  list of successful tests establishes nothing about unlisted inputs.
-/

/- REFERENCES
PAPER: Schkufza, Sharma, Aiken, Stochastic Superoptimization (ASPLOS 2013), pp. 305-316.
  url: https://theory.stanford.edu/~aiken/publications/papers/asplos13.pdf
  doi: 10.1145/2451116.2451150
  "Source for untrusted stochastic candidate exploration followed by validation."

PAPER: Schkufza, Sharma, Aiken, official errata to Stochastic Superoptimization.
  url: https://theory.stanford.edu/~aiken/publications/papers/asplos_13_errata.txt
  "Equations 6 and 14 use cost differences rather than the printed ratios."
-/

import PhysProof.Foundations.ItFromBit.ShortGapDetector
import Mathlib.Data.Finset.Card
import Mathlib.Logic.Relation

/-!
# Certification around untrusted program search

This module adds the incumbent algorithm and refinement invariant, reusing the
existing Brainfuck finite specification API at the concrete boundary. The
generic specification always demands `some`, so timeout or failure is not a
successful observation. The domain and observable projection are explicit data.
-/

namespace PhysProof.ItFromBit.CertifiedSuperoptimization

universe u v w

/-- A finite-domain optimization problem. `run` is the chosen observable
semantics: any hidden state or resource not represented here is outside the
contract. `none` denotes failure or timeout; successful outputs must equal
`expected`. `cost` is the chosen natural-valued objective, not necessarily time. -/
structure Problem (Program : Type u) (Input : Type v) (Output : Type w) where
  run : Program → Input → Option Output
  expected : Input → Output
  domain : Finset Input
  cost : Program → Nat

variable {Program : Type u} {Input : Type v} {Output : Type w}

/-- Successful agreement with the specification on a given test set. -/
def Passes (P : Problem Program Input Output) (tests : Finset Input) (p : Program) : Prop :=
  ∀ x ∈ tests, P.run p x = some (P.expected x)

instance [DecidableEq Output] (P : Problem Program Input Output)
    (tests : Finset Input) (p : Program) : Decidable (Passes P tests p) := by
  unfold Passes
  infer_instance

/-- Executable certificate check over the complete *declared* finite domain. -/
def check [DecidableEq Output] (P : Problem Program Input Output) (p : Program) : Bool :=
  decide (Passes P P.domain p)

/-- The finite executable check is exact for its stated domain and semantics. -/
theorem check_iff [DecidableEq Output] (P : Problem Program Input Output) (p : Program) :
    check P p = true ↔ Passes P P.domain p := by
  simp [check]

/-- Accept a candidate only after a successful domain check and a nonincreasing
cost comparison. The search engine may propose arbitrary incorrect candidates. -/
def accept [DecidableEq Output] (P : Problem Program Input Output)
    (incumbent candidate : Program) : Program :=
  if check P candidate && decide (P.cost candidate ≤ P.cost incumbent)
  then candidate else incumbent

/-- Feed an arbitrary proposal list to the certified incumbent. Candidate
generation is deliberately outside this algorithm and its trust boundary. -/
def search [DecidableEq Output] (P : Problem Program Input Output)
    (incumbent : Program) (proposals : List Program) : Program :=
  proposals.foldl (accept P) incumbent

#check check
#check accept
#check search

/-- One update retains correctness and never increases the chosen cost. -/
theorem accept_preserves [DecidableEq Output] (P : Problem Program Input Output)
    (incumbent candidate : Program) (h : Passes P P.domain incumbent) :
    Passes P P.domain (accept P incumbent candidate) ∧
      P.cost (accept P incumbent candidate) ≤ P.cost incumbent := by
  unfold accept
  split
  · rename_i hcheck
    have hc : check P candidate = true ∧ P.cost candidate ≤ P.cost incumbent := by
      simpa only [Bool.and_eq_true, decide_eq_true_eq] using hcheck
    exact ⟨(check_iff P candidate).mp hc.1, hc.2⟩
  · exact ⟨h, le_rfl⟩

/-- Main invariant: after any finite untrusted proposal sequence, the incumbent
still computes the specified successful outputs, at no higher cost. No search
distribution, proposal correctness, or oracle-soundness axiom is assumed. -/
theorem search_preserves [DecidableEq Output] (P : Problem Program Input Output)
    (incumbent : Program) (proposals : List Program) (h : Passes P P.domain incumbent) :
    Passes P P.domain (search P incumbent proposals) ∧
      P.cost (search P incumbent proposals) ≤ P.cost incumbent := by
  induction proposals generalizing incumbent with
  | nil => exact ⟨h, le_rfl⟩
  | cons candidate rest ih =>
    have hs := accept_preserves P incumbent candidate h
    have hr := ih (accept P incumbent candidate) hs.1
    exact ⟨hr.1, hr.2.trans hs.2⟩

/-- A checked candidate of no higher cost really becomes the new incumbent. -/
theorem accept_of_passes [DecidableEq Output] (P : Problem Program Input Output)
    (incumbent candidate : Program) (h : Passes P P.domain candidate)
    (hc : P.cost candidate ≤ P.cost incumbent) :
    accept P incumbent candidate = candidate := by
  simp [accept, (check_iff P candidate).mpr h, hc]

/-- Successful specification checking explicitly rules out timeouts on each
input in the declared domain. -/
theorem checked_isSome [DecidableEq Output] (P : Problem Program Input Output)
    (p : Program) (h : check P p = true) {x : Input} (hx : x ∈ P.domain) :
    (P.run p x).isSome = true := by
  rw [(check_iff P p).mp h x hx]
  rfl

/-! ## Counterexample refinement, with a finite growth bound -/

/-- The failed inputs are executable data, rather than an assumed verifier
response. This enumerates the entire declared finite domain. -/
def counterexamples [DecidableEq Output] (P : Problem Program Input Output)
    (p : Program) : Finset Input :=
  P.domain.filter fun x => P.run p x ≠ some (P.expected x)

/-- The exhaustive finite verifier finds a counterexample exactly when the
candidate fails its declared contract. -/
theorem counterexamples_nonempty_iff [DecidableEq Output]
    (P : Problem Program Input Output) (p : Program) :
    (counterexamples P p).Nonempty ↔ ¬ Passes P P.domain p := by
  simp only [counterexamples, Finset.filter_nonempty_iff, Passes]
  simp

/-- Refinement retains the previous tests and adds a concrete failing input. -/
def refine [DecidableEq Input] (tests : Finset Input) (x : Input) : Finset Input :=
  insert x tests

/-- Any counterexample to a test-passing candidate is fresh. Consequently the
refinement strictly grows the test set and excludes that candidate. -/
theorem refinement_progress [DecidableEq Input] [DecidableEq Output]
    (P : Problem Program Input Output) (tests : Finset Input) (p : Program)
    (hpass : Passes P tests p) {x : Input} (hx : x ∈ counterexamples P p) :
    x ∉ tests ∧ (refine tests x).card = tests.card + 1 ∧
      ¬ Passes P (refine tests x) p := by
  have hbad := (Finset.mem_filter.mp hx).2
  have hfresh : x ∉ tests := fun hm => hbad (hpass x hm)
  refine ⟨hfresh, Finset.card_insert_of_notMem hfresh, ?_⟩
  intro hnew
  exact hbad (hnew x (Finset.mem_insert_self x tests))

/-- Every strictly growing sequence of tests inside a finite domain has a
length bound. Combined with `refinement_progress`, this bounds consecutive
counterexample refinements; it asserts no optimizer convergence or existence
of a cheaper correct program. -/
theorem refinement_count_bound
    (domain : Finset Input) (tests : Nat → Finset Input) (n : Nat)
    (hsub : tests n ⊆ domain)
    (hgrow : ∀ k < n, (tests (k + 1)).card = (tests k).card + 1) :
    (tests 0).card + n ≤ domain.card := by
  have hcard : ∀ k ≤ n, (tests k).card = (tests 0).card + k := by
    intro k hk
    induction k with
    | zero => omega
    | succ k ih =>
      rw [hgrow k (by omega), ih (by omega)]
      omega
  rw [← hcard n le_rfl]
  exact Finset.card_le_card hsub

/-- Adding tests only removes candidates: the surviving set never expands. -/
theorem passes_refine_mono [DecidableEq Input] (P : Problem Program Input Output)
    (tests : Finset Input) (x : Input) (p : Program)
    (h : Passes P (refine tests x) p) : Passes P tests p := by
  intro y hy
  exact h y (Finset.mem_insert_of_mem hy)

/-! ## Small negative controls, executable in Lean's kernel -/

/-- A two-input example: program `true` computes identity and program `false`
always prints false. Both pass the lone false input; only identity passes both. -/
def sampleProblem : Problem Bool Bool Bool where
  run p x := some (p && x)
  expected := id
  domain := {false, true}
  cost p := if p then 2 else 1

/-- Passing examples is insufficient: a cheaper wrong program fits the sample
and is excluded by the full declared domain. -/
theorem samples_insufficient :
    Passes sampleProblem {false} false ∧
      check sampleProblem false = false ∧
      accept sampleProblem true false = true := by
  decide +kernel

/-- The certified incumbent survives arbitrary repeated wrong proposals. -/
example : search sampleProblem true [false, false, true, false] = true := by
  decide +kernel

/-- An implementation that always times out cannot pass a nonempty domain. -/
example : check (Problem.mk (fun (_ : Unit) (_ : Bool) => none)
    id {false, true} (fun _ => 0)) () = false := by
  decide +kernel

/-! ## Why untrusted search states can matter -/

/-- The semantics of a program consisting of `n` Boolean NOT instructions.
This is a small executable instruction language, not x86 or Brainfuck. -/
def runNots : Nat → Bool → Bool
  | 0, b => b
  | n + 1, b => !(runNots n b)

/-- Optimize Boolean identity in the NOT-only language by instruction count. -/
def notProblem : Problem Nat Bool Bool where
  run n b := some (runNots n b)
  expected := id
  domain := {false, true}
  cost := id

/-- A local mutation inserts or deletes exactly one NOT instruction. -/
def NotMove (p q : Nat) : Prop := p + 1 = q ∨ q + 1 = p

/-- Starting with two NOTs, every one-instruction mutation is incorrect. -/
theorem not_no_correct_move {q : Nat} (hmove : NotMove 2 q) :
    ¬ Passes notProblem notProblem.domain q := by
  have hq : q = 1 ∨ q = 3 := by unfold NotMove at hmove; omega
  rcases hq with rfl | rfl <;> decide +kernel

/-- No path of semantics-preserving one-instruction moves reaches the empty
program from two NOTs. Both endpoints nevertheless compute Boolean identity. -/
theorem not_no_correct_path :
    ¬ Relation.ReflTransGen
      (fun p q => NotMove p q ∧ Passes notProblem notProblem.domain q) 2 0 := by
  intro h
  have hfixed : ∀ {q : Nat}, Relation.ReflTransGen
      (fun p q => NotMove p q ∧ Passes notProblem notProblem.domain q) 2 q → q = 2 := by
    intro q hpath
    induction hpath with
    | refl => rfl
    | @tail b c _ hstep ih =>
      subst b
      exact False.elim (not_no_correct_move hstep.1 hstep.2)
  have := hfixed h
  omega

/-- Unrestricted search can take the local path two NOTs → one NOT → zero NOTs.
Its intermediate proposal is wrong, while the certified incumbent keeps two
NOTs until it can adopt the correct, cheaper empty program. -/
theorem not_path_through_wrong_candidate :
    NotMove 2 1 ∧ NotMove 1 0 ∧
      check notProblem 2 = true ∧ check notProblem 1 = false ∧
      check notProblem 0 = true ∧
      accept notProblem 2 1 = 2 ∧ search notProblem 2 [1, 0] = 0 ∧
      notProblem.cost 0 < notProblem.cost 2 := by
  unfold NotMove
  decide +kernel

/-! ## The existing Brainfuck gap detector as an actual consumer -/

open PhysProof.Interpretability PhysProof.ItFromBit.ShortGapDetector

/-- Optimize the actual interpreter's output on unary-encoded spectra. The
cost is flat instruction count; fuel and the finite domain remain explicit. -/
def gapProblem (spectra : Finset FiniteSpectrum) (fuel : Nat) :
    Problem (List BFInstruction) FiniteSpectrum (List UInt8) where
  run p spec := bfRunOnInput p (encodeUnary spec) fuel
  expected spec := [if hasGap spec then 1 else 0]
  domain := spectra
  cost := flatCount

/-- This specialization is exactly the existing Brainfuck finite-specification
predicate, with its total gap oracle. -/
theorem gap_passes_iff (spectra : Finset FiniteSpectrum) (fuel : Nat)
    (p : List BFInstruction) :
    Passes (gapProblem spectra fuel) spectra p ↔
      BFFuelBoundedMeets spectra encodeUnary fuel p gapOracle := Iff.rfl

/-- The in-tree 102-instruction detector provides a correct initial incumbent,
using its existing interpreter correctness theorem. -/
theorem gap_initial_passes (spectra : Finset FiniteSpectrum) (fuel : Nat)
    (hfuel : ∀ spec ∈ spectra, (encodeUnary spec).length * 25 + 1200 ≤ fuel) :
    Passes (gapProblem spectra fuel) spectra gapDetectorUnaryAST :=
  (gap_passes_iff spectra fuel _).mpr (gapDetector_meets_gapOracle spectra fuel hfuel)

/-- The existing all-encoding equivalence theorem supplies the shorter
candidate's certificate on every chosen finite domain. -/
theorem gap_tiny_passes (spectra : Finset FiniteSpectrum) (fuel : Nat)
    (hfuel : ∀ spec ∈ spectra, (encodeUnary spec).length * 25 + 1200 ≤ fuel) :
    Passes (gapProblem spectra fuel) spectra tinyGapDetector := by
  intro spec hs
  change bfRunOnInput tinyGapDetector (encodeUnary spec) fuel = _
  rw [tinyGapDetector_agrees_on_encodings spec fuel (hfuel spec hs)]
  exact gapDetectorUnary_correct spec fuel (hfuel spec hs)

/-- Offering the known shorter program actually updates the certified
incumbent; this is 19 versus 102 in the same instruction-count units. -/
theorem gap_accepts_tiny (spectra : Finset FiniteSpectrum) (fuel : Nat)
    (hfuel : ∀ spec ∈ spectra, (encodeUnary spec).length * 25 + 1200 ≤ fuel) :
    accept (gapProblem spectra fuel) gapDetectorUnaryAST tinyGapDetector = tinyGapDetector := by
  apply accept_of_passes _ _ _ (gap_tiny_passes spectra fuel hfuel)
  change flatCount tinyGapDetector ≤ flatCount gapDetectorUnaryAST
  rw [flatCount_tinyGapDetector, flatCount_gapDetectorUnaryAST]
  decide

/-- Concrete operational result: offering the existing short detector and
then any further proposals retains successful gap outputs and instruction count
at most 19. The domain, encoding, fuel and cost model are all visible. The short
program was found previously by hand; this theorem does not claim to discover it. -/
theorem gapSearch_with_tiny (spectra : Finset FiniteSpectrum) (fuel : Nat)
    (hfuel : ∀ spec ∈ spectra, (encodeUnary spec).length * 25 + 1200 ≤ fuel)
    (rest : List (List BFInstruction)) :
    BFFuelBoundedMeets spectra encodeUnary fuel
        (search (gapProblem spectra fuel) gapDetectorUnaryAST (tinyGapDetector :: rest))
        gapOracle ∧
      flatCount (search (gapProblem spectra fuel) gapDetectorUnaryAST
        (tinyGapDetector :: rest)) ≤ 19 := by
  have hstart := gap_tiny_passes spectra fuel hfuel
  have h := search_preserves (gapProblem spectra fuel) tinyGapDetector rest hstart
  simp only [search, List.foldl_cons, gap_accepts_tiny spectra fuel hfuel]
  exact ⟨(gap_passes_iff spectra fuel _).mp h.1,
    by simpa only [gapProblem, flatCount_tinyGapDetector] using h.2⟩

/-- Domain broadening fails: any tape domain including `[2,1]` rejects
unrestricted equivalence at every common fuel at least 1250. -/
theorem tiny_rejected_off_image (inputs : Finset (List UInt8))
    (hinput : [2, 1] ∈ inputs) (fuel : Nat) (hfuel : 1250 ≤ fuel) :
    ¬ BFFuelBoundedAgree inputs fuel tinyGapDetector gapDetectorUnaryAST := by
  intro h
  exact tinyGapDetector_differs_off_image_fuel fuel hfuel (h [2, 1] hinput)

/-- Nonempty gap and gapless spectra instantiate the acceptance theorem. -/
example : accept (gapProblem {[0, 2], [0, 1]} 1300)
    gapDetectorUnaryAST tinyGapDetector = tinyGapDetector := by
  apply gap_accepts_tiny
  intro spec hs
  simp only [Finset.mem_insert, Finset.mem_singleton] at hs
  rcases hs with rfl | rfl <;> decide +kernel

assert_pure_kernel check_iff
assert_pure_kernel accept_preserves
assert_pure_kernel search_preserves
assert_pure_kernel checked_isSome
assert_pure_kernel counterexamples_nonempty_iff
assert_pure_kernel refinement_progress
assert_pure_kernel refinement_count_bound
assert_pure_kernel samples_insufficient
assert_pure_kernel not_no_correct_path
assert_pure_kernel not_path_through_wrong_candidate
assert_pure_kernel gap_accepts_tiny
assert_pure_kernel gapSearch_with_tiny
assert_pure_kernel tiny_rejected_off_image

#print axioms search_preserves
#print axioms refinement_progress
#print axioms refinement_count_bound
#print axioms not_no_correct_path
#print axioms gapSearch_with_tiny
#print axioms tiny_rejected_off_image

end PhysProof.ItFromBit.CertifiedSuperoptimization
