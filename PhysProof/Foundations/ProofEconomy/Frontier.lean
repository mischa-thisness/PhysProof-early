/- @dashboard
id: problem_frontier
label: Problem Frontier (difficulty is unbounded)
phase: 10
difficulty: easy
blocks: tao_math2_compiled
blockedBy: verification_asymmetry
witness_level: intended
domain: metamathematics
desc: Slide 8 of Terence Tao's Math 2.0 lecture (Caltech, 2026-10-09): "the space of mathematical problems remains infinite; and the difficulty level of such problems is unbounded. Because of this, the future frontiers of mathematics will always continue to expand." For a proof system over a finite alphabet, with difficulty read as the length of the shortest proof, the step from the first clause to the second is a pigeonhole: only finitely many statements have a proof of length at most k, so if the system proves infinitely many statements, infinitely many lie beyond every budget k, and every budget is exceeded by a larger one that reaches something new. Under this reading the step is also an equivalence: "difficulty is unbounded" holds exactly when the system proves infinitely many statements (difficulty_unbounded_iff_infinite; the direction from unbounded difficulty to infinitely many provable statements needs no finite alphabet, unbounded_imp_infinite; the direction from infinitely many provable statements to unbounded difficulty, difficulty_unbounded, can fail without one, natConcl_infinite_not_unbounded). The pigeonhole derives slide 8's second clause from the module's rendering of the first (itself only a reading of "the space of mathematical problems remains infinite") and captures no further content of "unbounded"; unbounded difficulty here can be nothing more than unbounded statement size (echo_provableWithin_iff, echo_provable_infinite). The antecedent is a hypothesis of the theorems, not a result: it says only that the system has infinitely many distinct outputs (provable_infinite_iff_range_infinite). A system proving finitely many statements fails it, but every proof system of mathematical interest meets it (one proving n = n for every numeral already does), so under this reading slide 8's second clause, and its third clause read without time (`reach_extends_without_end`), hold for every such system over a finite alphabet, whatever the state of mathematics or of AI tools; read in time, the third clause also needs a budget schedule that grows without bound (`schedule_reaches_all_iff_unbounded`). What expands is the reach (the statements provable within budget k); the set of provable statements beyond budget k can only shrink as k grows, and the reach need not grow at every step (evenConcl_in_scope_but_stalls). Read as reach_extends_without_end, "will always continue to expand" has no time in it: beyond every budget there is something new to reach. Read in time, with a budget schedule, the reach keeps growing only if the budget grows without bound: an unbounded schedule reaches each provable statement at some finite time (schedule_eventually_reaches), a bounded one leaves infinitely many provable statements unreached at every time (bounded_schedule_misses_infinitely_many), and given the antecedent a schedule reaches every provable statement exactly when it is unbounded (schedule_reaches_all_iff_unbounded). That budgets grow without bound is a premise about future effort and capability which the module assumes and does not derive. A parenthesis in Tao's 2026-09-08 thread, that difficulty "can even be undecidable", is not formalized here; read as "no algorithm decides whether a problem has any certificate at all" it is the halting problem, already in the tree as certificate_search_uncomputable, which is about Partrec codes rather than this module's proof systems.
relevance: Tao's answer to the impression that AI is closing mathematics rests on the infinitude of problems and the unboundedness of difficulty. Compiling it separates what is a theorem (no finite proof budget covers all provable statements: a counting fact) from what is empirical (most problems "at the current frontier" remain unsolved even with massive compute: not recorded here), and shows how little the counting fact adds under the shortest-proof reading over a finite alphabet: unbounded difficulty is equivalent to infinitely many provable statements, and can be nothing more than statements getting longer. It also says what "expand" can mean: the reach grows without end, but need not grow at every step, and each provable statement is reached at some finite budget; read in time, the reach keeps growing only under a budget that grows without bound, a premise the module assumes. And it notes that the antecedent is cheap: it says only that the system has infinitely many distinct outputs (proved), which every proof system of mathematical interest has (a remark, not a theorem), so under this reading the theorems carry no information about the state of mathematics or of AI.
diffRationale: List.finite_length_le for the finite alphabet, image/preimage of finite sets under concl and Option.some, Set.Infinite.diff for the frontier; the converse by bounding the lengths of chosen proofs over a finite set (Set.Finite.bddAbove); the range characterization by preimage and image under Option.some; the bounded schedule by monotonicity from frontier_infinite at the bound; the infinite-alphabet, unary, even and echo systems by explicit proofs. Zero sorrys, zero axioms. A pigeonhole, labelled as such, with its converse.
ref: Tao, "Math 2.0", Caltech (2026-10-09), slides 8 and 13; Tao, Mastodon thread 2026-09-08 (the drinking-water-and-ocean analogy)
url: https://teorth.github.io/tao-web/slides/math-2-0-caltech-2026.pdf
links:
  - Math 2.0, Compiled (companion paper) | https://physproof.thisness.us/math-2-0 | paper
  - Tao, Math 2.0 (Caltech 2026 slides) | https://teorth.github.io/tao-web/slides/math-2-0-caltech-2026.pdf | paper
  - Tao, Mastodon thread on scarcity among infinitely many problems (2026-09-08) | https://mathstodon.xyz/@tao/117237320796901560 | paper
  - The Extractable Fraction, Compiled (verification asymmetry) | https://physproof.thisness.us/extractable-fraction | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-10-11
-/

/- NARRATIVE
Slide 8 of Tao's Caltech lecture answers the press-release impression that AI
is closing mathematics: "most of the problems at the current frontier of
mathematics remain unsolved, even with massive computational expenditure.
Indeed, the space of mathematical problems remains infinite; and the difficulty
level of such problems is unbounded. Because of this, the future frontiers of
mathematics will always continue to expand."

The first sentence is empirical and is not recorded here. The second and third
have a precise core once "difficulty" is given one concrete reading: the length
of the shortest proof in a fixed proof system over a finite alphabet. Then the
argument is a pigeonhole. There are only finitely many strings of length at
most `k`, so only finitely many statements have a proof that short
(`provableWithin_finite`). If the system proves infinitely many statements,
infinitely many of them have no proof within any given budget
(`frontier_infinite`), and every budget is exceeded by a larger one that
reaches a statement the smaller one could not (`reach_extends_without_end`).

Under this reading the pigeonhole is also an equivalence. If every budget
leaves some provable statement beyond it, the system proves infinitely many
statements, over any alphabet (`unbounded_imp_infinite`). Over a finite
alphabet, "difficulty is unbounded" is therefore equivalent to "infinitely many
statements are provable" (`difficulty_unbounded_iff_infinite`), and so is "the
reach extends without end" (`reach_extends_iff_infinite`), a reading with no
time in it (see below). The only step with content is the one from infinitely
many provable statements to unbounded difficulty (`difficulty_unbounded`, the
`.mpr` direction of the equivalence), and it needs the finite alphabet: over
the alphabet `ℕ`, where the one-letter string `[n]` proves `n`, infinitely many statements
are provable and every one of them has a proof of length 1
(`natConcl_infinite_not_unbounded`). So the pigeonhole derives slide 8's second
clause from the module's rendering of the first and captures no further content
of "unbounded"; and that rendering ("the system proves infinitely many
statements") is itself only a reading of "the space of mathematical problems
remains infinite".

The reading also does not separate difficulty from size. In the unary witness
below, the shortest proof of `n` is `n` written in unary: the "hard"
statements are simply the big ones. When statements are themselves strings,
the echo system, in which every statement's shortest proof is exactly one
symbol longer than the statement (`echo_provableWithin_iff`), satisfies the
antecedent too (`echo_provable_infinite`). Unbounded difficulty can here be
nothing more than unbounded statement size. Difficulty unbounded relative to
statement length would need a different theorem, which this module does not
prove.

Two sets move as the budget grows. The reach, the statements provable within
budget `k`, can only grow (`reach_mono`). The set `frontier_infinite` calls the
frontier, the provable statements beyond budget `k`, can only shrink
(`frontier_antitone`); under the antecedent it never becomes finite, which is
the sense in which it never closes. What expands is the reach, and it need not
expand at every step. The even system, whose theorems all have even-length
proofs, satisfies the antecedent and has unbounded difficulty, yet budget
`2m + 1` reaches nothing that budget `2m` did not
(`evenConcl_in_scope_but_stalls`).

Read as `reach_extends_without_end`, slide 8's "will always continue to expand"
has no time in it: beyond every budget there is something new to reach. That is
not the claim that anything will be reached. Read in time, with a budget
schedule `budget : ℕ → ℕ` standing for the effort available at time `t`, the
reach at time `t` is the reach of budget `budget t`, and the picture has two
halves. At any one time `t`, the schedule leaves infinitely many provable
statements unreached (`budget_never_exhausts`; this is `frontier_infinite` at
`k := budget t`, and the schedule plays no role). Cumulatively, an unbounded
schedule reaches every provable statement, since each has a proof of some
finite length (`schedule_eventually_reaches`, `schedule_reach_iUnion`), while a
bounded one leaves infinitely many provable statements unreached at every time
(`bounded_schedule_misses_infinitely_many`). Given the antecedent, a schedule
reaches every provable statement exactly when it is unbounded
(`schedule_reaches_all_iff_unbounded`). So under an unbounded schedule no
provable statement stays out of reach forever, and what never happens is that
one budget reaches them all; under a bounded schedule the reach never passes
the reach of the bound. That budgets grow without bound is a premise about
future effort and capability: `schedule_eventually_reaches` takes it as a
hypothesis, and nothing here derives it. Slide 8 grounds the expansion in its
two preceding clauses ("Because of this"). Tao ties expansion to tools in
separate remarks: slide 12 says "Once we adopt AI more imaginatively, the
research frontier of mathematics will expand significantly", and post 2/4 of
the 2026-09-08 thread says a tool can "enlarge the radius of the sphere of
results one can plausibly reach". Reading budget growth as such capability
growth is ours.

The antecedent is satisfiable: in the unary system where the string of length
`n` proves the statement `n`, every natural number is provable and its minimal
proof length is exactly `n` (`unary_provableWithin_iff`,
`unary_provable_infinite`). In the bare model it is a genuine hypothesis: a
system in which no string proves anything fails it. But it says no more than
that `concl` has infinitely many distinct outputs
(`provable_infinite_iff_range_infinite`), and every proof system of
mathematical interest meets it: one that proves `n = n` for every numeral
already proves infinitely many statements. Tao treats the infinitude of
problems as cheap too: "One can easily generate any number of open problems in
mathematics at will" (2026-09-08, post 1/4), though his problems are questions,
which need not have proofs. So under this reading slide 8's second clause, and
its third clause read without time (`reach_extends_without_end`), hold for
every such system over a finite alphabet, whatever the state of mathematics or
of AI tools; read in time, the third clause also needs a budget schedule that
grows without bound (`schedule_reaches_all_iff_unbounded`). The model fixes the system, and has no time in
it apart from budget schedules, so the "remains" of "remains infinite" is not
represented.

A parenthesis in Tao's 2026-09-08 thread says the difficulty level of problems
is unbounded "and can even be undecidable". It is not formalized here. Read as
"no algorithm decides whether a problem has any certificate at all", it is the
halting problem, already in the tree as `certificate_search_uncomputable`
(`Foundations/Interpretability/VerificationAsymmetry.lean`). That is a reading,
not an identity: the theorem is about `Nat.Partrec.Code` and step-bounded
certificates, not about this module's proof systems or its shortest-proof
measure. The other reading, an individual statement with no proof either way,
is not formalized.

Shortest-proof length in a fixed system is one crude, static axis of
difficulty. Tao's "difficulty landscape" (2026-09-08, post 2/4; the term is
also on slide 13) is difficulty relative to known methods: which questions are
very easy, which can be solved only with some effort, which are impossible. It
flattens as techniques and tools advance, and awareness of it informs the
judgement of which questions are worth highlighting. Slide 13 says the
landscape "has a significantly different shape now that powerful AI tools are
available". Shortest-proof length does not change when tools improve, so this
module models neither the landscape nor the judgement it informs.
-/

/- PLAIN
Imagine a library where every book is a proof, written with a fixed alphabet. There are only so many books of up to a hundred letters, so only so many facts can be proved in a hundred letters or fewer. If the library proves infinitely many facts, as any real library of mathematics does, then however long a book you allow, all but finitely many provable facts need a longer one. That is the solid part of the claim that the frontier always expands, and under this reading it is all there is: "some fact is always out of reach" and "the library proves infinitely many facts" turn out to be the same statement, and in the simplest libraries the facts that need long books are just the long facts. If you keep raising the length limit without end, every single fact is eventually reached; what never happens is that one limit reaches them all. If the limit stops rising, infinitely many facts are never reached, and nothing about the library says the limit will keep rising. And not every extra letter of budget unlocks something new; some lengths may have no new facts at all.
confidence: 84
breaks: shortest-proof length is a stand-in for difficulty; a short proof can be very hard to find and a long one routine; the counting argument holds even when every fact is easy relative to its own length, so "unbounded" may only mean "the facts get longer"; the measure does not change when new tools arrive, while Tao's difficulty landscape does; "always continue to expand" is read either with no time in it or, in time, under a length limit assumed to keep rising; and the library picture says nothing about which facts are worth reading.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="40" cy="40" r="10" stroke="var(--green)"/>
  <circle cx="40" cy="40" r="20" stroke="var(--amber)" stroke-dasharray="3 3"/>
  <circle cx="40" cy="40" r="30" stroke="var(--red)" stroke-dasharray="1.5 3"/>
  <circle cx="40" cy="40" r="2" stroke="var(--text2)"/>
  <path d="M60 60 L 74 74" stroke="var(--text3)"/>
  <path d="M68 74 L 74 74 L 74 68" stroke="var(--text3)"/>
</svg>
-/

/- REFERENCES
PAPER: Tao, "Math 2.0", AIM Public Lecture Series, Caltech (2026-10-09)
  url: https://teorth.github.io/tao-web/slides/math-2-0-caltech-2026.pdf
  "Slide 8, 'The new frontiers of mathematics', quoted in the narrative. Slide 12, a separate remark tying expansion to tools: 'Once we adopt AI more imaginatively, the research frontier of mathematics will expand significantly.' Slide 13 uses the term 'difficulty landscape': 'This will help map out the new “difficulty landscape” of the research frontier'."

PAPER: Tao, Mastodon thread, 2026-09-08 (posts 1/4 to 4/4)
  url: https://mathstodon.xyz/@tao/117237320796901560
  "Post 1/4: 'a country or region can suffer a critical shortage of drinking water while simultaneously being surrounded by a massive ocean.' Post 1/4 anticipates an objection to the scarcity point: it 'may seem unintuitive at first, since the set of possible problems one could ask is infinite'. He answers it with the analogy and adds 'One can easily generate any number of open problems in mathematics at will'. This module does not prove that infinitude. Its headline theorems (`frontier_infinite`, `difficulty_unbounded`, `reach_extends_without_end`) take 'the system proves infinitely many statements' as a hypothesis, which is only a reading of Tao's remark: the questions one could ask are a wider set and need not have proofs. The module exhibits toy systems satisfying the hypothesis (`unary_provable_infinite`), shows that it says only that the system has infinitely many distinct outputs (`provable_infinite_iff_range_infinite`), and shows it equivalent to unbounded difficulty over a finite alphabet (`difficulty_unbounded_iff_infinite`). The scarcity of PROMISING problems is a judgement the module does not formalize. Post 2/4: the 'difficulty landscape' is 'what questions are very easy to answer with known methods, which ones can be solved but only with some effort, and which ones are impossible', and every new advance 'reduces the difficulty of solving problems'; a tool can also 'enlarge the radius of the sphere of results one can plausibly reach'. Post 3/4: AI-hard problems '(which certainly still exist, given that the difficulty level of problems are unbounded, and can even be undecidable)'. The AI-views summary page labels this thread 'Drinking water beside an ocean'; that label is the page's, not Tao's."
-/

import Mathlib.Data.Set.Finite.List
import Mathlib.Order.Interval.Set.Infinite
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option linter.style.longLine false

/-!
# PhysProof.Foundations.ProofEconomy.Frontier

Slide 8 of Tao's *Math 2.0* lecture as a pigeonhole theorem, with its converse
and with what the pigeonhole does not say. Companion paper: *Math 2.0,
Compiled* (`Papers/math-2-0/`, V1.0, `/math-2-0`).

## The setting

A proof system is a partial map `concl : List α → Option S` from strings over
an alphabet `α` to the statement each string proves. `Provable concl s` means
some string proves `s`; `ProvableWithin concl k s` means some string of length
at most `k` does. The pigeonhole needs `α` finite.

## Main results

| Theorem | Reading |
|---|---|
| `provableWithin_finite` | over a finite alphabet, only finitely many statements are provable within any budget |
| `frontier_infinite` | if infinitely many statements are provable, infinitely many lie beyond every budget |
| `difficulty_unbounded` | …so for every budget some provable statement lies beyond it |
| `reach_extends_without_end` | every budget is exceeded by a larger one that reaches something new |
| `unbounded_imp_infinite` | unbounded difficulty implies infinitely many provable statements, over any alphabet (the converse of `difficulty_unbounded`) |
| `difficulty_unbounded_iff_infinite` | over a finite alphabet, "difficulty is unbounded" is equivalent to the antecedent |
| `reach_extends_iff_infinite` | …and so is "the reach extends without end", a reading with no time in it |
| `natConcl_infinite_not_unbounded` | the direction from infinitely many provable statements to unbounded difficulty (`difficulty_unbounded`, the `.mpr` of the equivalence) can fail over an infinite alphabet |
| `provable_infinite_iff_range_infinite` | the antecedent says only that `concl` has infinitely many distinct outputs |
| `echo_provableWithin_iff`, `echo_provable_infinite` | a system satisfying the antecedent (`echo_provable_infinite`) in which every statement's shortest proof is its own length plus one (`echo_provableWithin_iff`) |
| `reach_mono`, `frontier_antitone` | the reach can only grow with the budget; the set of provable statements beyond the budget can only shrink |
| `evenConcl_in_scope_but_stalls` | a system satisfying the antecedent whose reach adds nothing at any odd budget |
| `schedule_eventually_reaches` | any unbounded budget schedule reaches each provable statement at some finite time |
| `bounded_schedule_misses_infinitely_many` | under a bounded budget schedule, infinitely many provable statements are unreached at every time |
| `schedule_reaches_all_iff_unbounded` | given the antecedent, a schedule reaches every provable statement exactly when it is unbounded |
| `unary_provableWithin_iff`, `unary_provable_infinite` | the antecedent is satisfiable: in a unary witness every natural number is provable (`unary_provable_infinite`) with minimal proof length `n` (`unary_provableWithin_iff`) |

`budget_never_exhausts` is `frontier_infinite` at `k := budget t`; the schedule
plays no role, and it is kept only as a restatement.

## Modelling choices, named

Difficulty is the length of the shortest proof in one fixed proof system. The
system is a bare partial map from strings to statements: no inference rules, no
axioms, no cost of finding a proof. "The space of mathematical problems remains
infinite" is read as "the system proves infinitely many statements". Nothing
depends on known methods or tools, so the measure does not change when tools
improve. The system is fixed; time enters only through a budget schedule
`budget : ℕ → ℕ`, and whether it grows without bound is a hypothesis.

## Honest scope

Under this reading, over a finite alphabet, "difficulty is unbounded" is
equivalent to the antecedent (`difficulty_unbounded_iff_infinite`): the
pigeonhole derives slide 8's second clause from the module's rendering of the
first (itself only a reading of "the space of mathematical problems remains
infinite") and captures no further content of "unbounded". Unbounded
difficulty can be nothing more than unbounded statement size
(`echo_provableWithin_iff`, `echo_provable_infinite`). The antecedent is a
hypothesis, not a result about any system Tao means; it says only that the
system has infinitely many distinct outputs
(`provable_infinite_iff_range_infinite`), which every proof system of
mathematical interest has, so under this reading the conclusions carry no
information about the state of mathematics or of AI. "Will always continue to
expand", read as `reach_extends_without_end`, has no time in it; read in time
it needs a budget that grows without bound
(`schedule_reaches_all_iff_unbounded`), a premise the module does not derive.
The theorems say nothing about which statements are worth proving, about
difficulty relative to known methods (Tao's "difficulty landscape"), or about
undecidability.
-/

namespace PhysProof.ProofEconomy

variable {α S : Type*}

/-- `s` has a proof in the system `concl`. -/
def Provable (concl : List α → Option S) (s : S) : Prop := ∃ π, concl π = some s

/-- `s` has a proof of length at most `k`. -/
def ProvableWithin (concl : List α → Option S) (k : ℕ) (s : S) : Prop :=
  ∃ π : List α, π.length ≤ k ∧ concl π = some s

/-- A statement provable within some budget is provable. -/
theorem ProvableWithin.provable {concl : List α → Option S} {k : ℕ} {s : S}
    (h : ProvableWithin concl k s) : Provable concl s :=
  let ⟨π, _, hπ⟩ := h; ⟨π, hπ⟩

/-- A statement provable within budget `k` is provable within any larger budget. -/
theorem ProvableWithin.mono {concl : List α → Option S} {k k' : ℕ} (hk : k ≤ k') {s : S}
    (h : ProvableWithin concl k s) : ProvableWithin concl k' s :=
  let ⟨π, hl, hπ⟩ := h; ⟨π, hl.trans hk, hπ⟩

/-! ## Reach and frontier: which set grows -/

/-- **The reach can only grow with the budget.** The statements provable
    within budget `k` are among those provable within any larger budget. This
    is the set that expands. -/
theorem reach_mono {concl : List α → Option S} {k k' : ℕ} (hk : k ≤ k') :
    {s | ProvableWithin concl k s} ⊆ {s | ProvableWithin concl k' s} :=
  fun _ h => h.mono hk

/-- **The set called the frontier can only shrink.** The provable statements
    beyond budget `k'` are among those beyond any smaller budget `k`. The set
    that `frontier_infinite` shows infinite never grows as the budget grows;
    what expands is the reach (`reach_mono`). -/
theorem frontier_antitone {concl : List α → Option S} {k k' : ℕ} (hk : k ≤ k') :
    {s | Provable concl s ∧ ¬ ProvableWithin concl k' s} ⊆
      {s | Provable concl s ∧ ¬ ProvableWithin concl k s} :=
  fun _ ⟨hp, hn⟩ => ⟨hp, fun h => hn (h.mono hk)⟩

/-! ## Unbounded difficulty implies infinitely many provable statements, over any alphabet -/

/-- **Unbounded difficulty forces infinitely many provable statements**, over
    any alphabet. If every budget leaves some provable statement unreached, the
    provable statements are infinite: a finite set of them would have a longest
    chosen proof, and that length would be a budget reaching them all. With
    `difficulty_unbounded`, this makes the two equivalent over a finite alphabet
    (`difficulty_unbounded_iff_infinite`). -/
theorem unbounded_imp_infinite {concl : List α → Option S}
    (h : ∀ k, ∃ s, Provable concl s ∧ ¬ ProvableWithin concl k s) :
    {s | Provable concl s}.Infinite := by
  intro hfin
  classical
  let f : S → ℕ := fun s => if hs : Provable concl s then (Classical.choose hs).length else 0
  obtain ⟨K, hK⟩ := (hfin.image f).bddAbove
  obtain ⟨s, hs, hn⟩ := h K
  apply hn
  refine ⟨Classical.choose hs, ?_, Classical.choose_spec hs⟩
  have hfs : f s ≤ K := hK ⟨s, hs, rfl⟩
  simpa [f, dif_pos hs] using hfs

/-! ## What the antecedent says -/

/-- **The antecedent says only that the system has infinitely many distinct
    outputs**, over any alphabet. "The system proves infinitely many
    statements" is a hypothesis of the headline theorems, not a result: a
    system with finitely many outputs fails it. But any system whose map
    `concl` takes infinitely many values meets it, so every proof system of
    mathematical interest does (one proving `n = n` for every numeral already
    has infinitely many outputs; that remark is prose, not a theorem here). -/
theorem provable_infinite_iff_range_infinite (concl : List α → Option S) :
    {s | Provable concl s}.Infinite ↔ (Set.range concl).Infinite := by
  have hEq : {s | Provable concl s} = Option.some ⁻¹' Set.range concl := by
    ext s
    simp [Provable, Set.mem_range]
  constructor
  · intro h hfin
    exact h (hEq ▸ hfin.preimage (Option.some_injective S).injOn)
  · intro h hfin
    apply h
    have hsub : Set.range concl ⊆ insert none (Option.some '' {s | Provable concl s}) := by
      rintro _ ⟨π, rfl⟩
      cases hc : concl π with
      | none => exact Or.inl rfl
      | some s => exact Or.inr ⟨s, ⟨π, hc⟩, rfl⟩
    exact ((hfin.image _).insert none).subset hsub

/-! ## Cumulative reach: every provable statement is reached eventually -/

/-- **Any unbounded budget schedule reaches each provable statement at some
    finite time.** Each provable statement has a proof of some finite length,
    and an unbounded schedule eventually reaches that length. This is the
    cumulative reading that `budget_never_exhausts` does not cover: under an
    unbounded schedule no provable statement stays out of reach forever. The
    unboundedness `hb` is a hypothesis, not derived; under a bounded schedule
    infinitely many provable statements are never reached
    (`bounded_schedule_misses_infinitely_many`). -/
theorem schedule_eventually_reaches {concl : List α → Option S}
    (budget : ℕ → ℕ) (hb : ∀ k, ∃ t, k ≤ budget t) {s : S} (hs : Provable concl s) :
    ∃ t, ProvableWithin concl (budget t) s := by
  obtain ⟨π, hπ⟩ := hs
  obtain ⟨t, ht⟩ := hb π.length
  exact ⟨t, π, ht, hπ⟩

/-- **The union of the reaches of an unbounded schedule is every provable
    statement.** -/
theorem schedule_reach_iUnion {concl : List α → Option S}
    (budget : ℕ → ℕ) (hb : ∀ k, ∃ t, k ≤ budget t) :
    (⋃ t, {s | ProvableWithin concl (budget t) s}) = {s | Provable concl s} := by
  ext s
  simp only [Set.mem_iUnion, Set.mem_setOf_eq]
  exact ⟨fun ⟨_, h⟩ => h.provable, fun hs => schedule_eventually_reaches budget hb hs⟩

/-! ## The pigeonhole, over a finite alphabet -/

variable [Finite α]

/-- **Only finitely many statements are provable within any budget**, over a
    finite alphabet. -/
theorem provableWithin_finite (concl : List α → Option S) (k : ℕ) :
    {s | ProvableWithin concl k s}.Finite := by
  have hL : {l : List α | l.length ≤ k}.Finite := List.finite_length_le α k
  have hsub : {s | ProvableWithin concl k s} ⊆ Option.some ⁻¹' (concl '' {l | l.length ≤ k}) := by
    rintro s ⟨π, hπ, hc⟩
    exact ⟨π, hπ, hc⟩
  exact ((hL.image concl).preimage (Option.some_injective S).injOn).subset hsub

/-- **The frontier is infinite.** If the system proves infinitely many
    statements, infinitely many of them have no proof within budget `k`. The set
    can only shrink as `k` grows (`frontier_antitone`), but under this
    hypothesis it never becomes finite. -/
theorem frontier_infinite {concl : List α → Option S} (hinf : {s | Provable concl s}.Infinite)
    (k : ℕ) : {s | Provable concl s ∧ ¬ ProvableWithin concl k s}.Infinite := by
  have := hinf.diff (provableWithin_finite concl k)
  simpa [Set.diff_eq, Set.setOf_and] using this

/-- **Difficulty is unbounded.** For every budget, some provable statement lies
    beyond it. Over a finite alphabet this is equivalent to its hypothesis
    (`difficulty_unbounded_iff_infinite`). -/
theorem difficulty_unbounded {concl : List α → Option S} (hinf : {s | Provable concl s}.Infinite)
    (k : ℕ) : ∃ s, Provable concl s ∧ ¬ ProvableWithin concl k s :=
  (frontier_infinite hinf k).nonempty

/-- **Unbounded difficulty is equivalent to infinitely many provable
    statements**, over a finite alphabet, with difficulty read as shortest-proof
    length. The pigeonhole derives slide 8's second clause from the module's
    rendering of its first and captures no further content of "unbounded". The
    finite alphabet is needed for the direction from infinitely many provable
    statements to unbounded difficulty (`.mpr`, `difficulty_unbounded`; it
    fails without one, `natConcl_infinite_not_unbounded`), not for the
    direction from unbounded difficulty to infinitely many provable statements
    (`.mp`, `unbounded_imp_infinite`). -/
theorem difficulty_unbounded_iff_infinite {concl : List α → Option S} :
    (∀ k, ∃ s, Provable concl s ∧ ¬ ProvableWithin concl k s) ↔
      {s | Provable concl s}.Infinite :=
  ⟨unbounded_imp_infinite, fun h k => difficulty_unbounded h k⟩

/-- **Reach extends without end.** Every budget is exceeded by a larger one that
    reaches a statement the smaller one could not. -/
theorem reach_extends_without_end {concl : List α → Option S}
    (hinf : {s | Provable concl s}.Infinite) (k : ℕ) :
    ∃ k' > k, ∃ s, ProvableWithin concl k' s ∧ ¬ ProvableWithin concl k s := by
  obtain ⟨s, ⟨π, hπ⟩, hnot⟩ := difficulty_unbounded hinf k
  have hlen : k < π.length := by
    by_contra hle
    exact hnot ⟨π, not_lt.1 hle, hπ⟩
  exact ⟨π.length, hlen, s, ⟨π, le_rfl, hπ⟩, hnot⟩

/-- **The reach extends without end exactly when infinitely many statements are
    provable**, over a finite alphabet. Read as `reach_extends_without_end`,
    slide 8's "the future frontiers of mathematics will always continue to
    expand" is, like "difficulty is unbounded", equivalent to the antecedent.
    This reading has no time in it: beyond every budget there is something new
    to reach, not that anything will be reached. Read in time, the reach at
    time `t` is the reach of a budget `budget t`; it keeps growing only if the
    schedule is unbounded, which is a hypothesis of
    `schedule_eventually_reaches` and is not derived. Given the antecedent,
    under any bounded schedule infinitely many provable statements stay
    unreached at every time (`bounded_schedule_misses_infinitely_many`), and a
    schedule reaches every provable statement exactly when it is unbounded
    (`schedule_reaches_all_iff_unbounded`). -/
theorem reach_extends_iff_infinite {concl : List α → Option S} :
    (∀ k, ∃ k' > k, ∃ s, ProvableWithin concl k' s ∧ ¬ ProvableWithin concl k s) ↔
      {s | Provable concl s}.Infinite := by
  refine ⟨fun h => unbounded_imp_infinite fun k => ?_, fun h k => reach_extends_without_end h k⟩
  obtain ⟨k', -, s, hs, hn⟩ := h k
  exact ⟨s, hs.provable, hn⟩

/-- **At any one time, a budget schedule leaves infinitely many provable
    statements unreached.** This is `frontier_infinite` at `k := budget t`
    (definitionally); the schedule plays no role. It says nothing cumulative:
    any unbounded schedule reaches each provable statement at some finite time
    (`schedule_eventually_reaches`). -/
theorem budget_never_exhausts {concl : List α → Option S}
    (hinf : {s | Provable concl s}.Infinite) (budget : ℕ → ℕ) (t : ℕ) :
    {s | Provable concl s ∧ ¬ ProvableWithin concl (budget t) s}.Infinite :=
  frontier_infinite hinf (budget t)

/-- **Under a bounded budget schedule, infinitely many provable statements are
    never reached.** If the system proves infinitely many statements and every
    budget of the schedule is at most `B`, infinitely many provable statements
    are unreached at every time: they lie beyond budget `B`
    (`frontier_infinite`), and the reach at each time is inside the reach of
    `B` (`reach_mono`). The antecedent alone does not make the reach grow in
    time; that needs the schedule to be unbounded. -/
theorem bounded_schedule_misses_infinitely_many {concl : List α → Option S}
    (hinf : {s | Provable concl s}.Infinite) (budget : ℕ → ℕ) (B : ℕ)
    (hB : ∀ t, budget t ≤ B) :
    {s | Provable concl s ∧ ∀ t, ¬ ProvableWithin concl (budget t) s}.Infinite := by
  refine (frontier_infinite hinf B).mono ?_
  rintro s ⟨hp, hn⟩
  exact ⟨hp, fun t h => hn (h.mono (hB t))⟩

/-- **A budget schedule reaches every provable statement exactly when it is
    unbounded**, for a system proving infinitely many statements over a finite
    alphabet. One direction is `schedule_eventually_reaches` (any alphabet, no
    antecedent needed); the other is `bounded_schedule_misses_infinitely_many`.
    So if slide 8's third clause is read in time, as "each provable statement
    is reached at some time", then given the antecedent it is exactly the
    premise that budgets grow without bound, which nothing here derives. -/
theorem schedule_reaches_all_iff_unbounded {concl : List α → Option S}
    (hinf : {s | Provable concl s}.Infinite) (budget : ℕ → ℕ) :
    (∀ s, Provable concl s → ∃ t, ProvableWithin concl (budget t) s) ↔
      ∀ k, ∃ t, k ≤ budget t := by
  refine ⟨fun h => ?_, fun hb _ hs => schedule_eventually_reaches budget hb hs⟩
  by_contra hne
  push Not at hne
  obtain ⟨B, hB⟩ := hne
  obtain ⟨s, hs, hn⟩ :=
    (bounded_schedule_misses_infinitely_many hinf budget B fun t => (hB t).le).nonempty
  obtain ⟨t, ht⟩ := h s hs
  exact hn t ht

/-! ## The antecedent is satisfiable: a unary witness -/

/-- The unary system: the string of length `n` proves the statement `n`. -/
def unaryConcl : List Unit → Option ℕ := fun l => some l.length

/-- In the unary system, `n` is provable within `k` iff `n ≤ k`: its minimal
    proof length is exactly `n`. The shortest proof of `n` is `n` written in
    unary, so the "hard" statements are simply the big ones. -/
theorem unary_provableWithin_iff (k n : ℕ) : ProvableWithin unaryConcl k n ↔ n ≤ k := by
  constructor
  · rintro ⟨π, hπ, hc⟩
    simp only [unaryConcl, Option.some.injEq] at hc
    omega
  · intro h
    exact ⟨List.replicate n (), by simpa using h, by simp [unaryConcl]⟩

/-- Every natural number is provable in the unary system. -/
theorem unary_provable_infinite : {n | Provable unaryConcl n}.Infinite := by
  have : {n | Provable unaryConcl n} = Set.univ := by
    ext n
    simp only [Set.mem_setOf_eq, Set.mem_univ, iff_true]
    exact ⟨List.replicate n (), by simp [unaryConcl]⟩
  rw [this]
  exact Set.infinite_univ

/-- **Non-vacuity of the antecedent.** The unary system satisfies the hypothesis
    of `difficulty_unbounded`, so the theorem applies to it. By
    `difficulty_unbounded_iff_infinite` this is the same fact as
    `unary_provable_infinite`, restated. -/
example (k : ℕ) : ∃ n, Provable unaryConcl n ∧ ¬ ProvableWithin unaryConcl k n :=
  difficulty_unbounded unary_provable_infinite k

/-- **The antecedent is a genuine hypothesis in the bare model.** A system in
    which no string proves anything fails it. -/
example : ¬ {n | Provable (fun _ : List Unit => (none : Option ℕ)) n}.Infinite := by
  intro h
  apply h
  have : {n | Provable (fun _ : List Unit => (none : Option ℕ)) n} = ∅ := by
    ext n
    simp [Provable]
  rw [this]
  exact Set.finite_empty

/-! ## The finite alphabet is needed: an infinite-alphabet system -/

/-- A system over the infinite alphabet `ℕ`: the one-letter string `[n]` proves
    `n`, and no other string proves anything. -/
def natConcl : List ℕ → Option ℕ
  | [n] => some n
  | _ => none

/-- In `natConcl`, every statement has a proof of length 1. -/
theorem natConcl_provableWithin_one (n : ℕ) : ProvableWithin natConcl 1 n :=
  ⟨[n], le_rfl, rfl⟩

/-- Every natural number is provable in `natConcl`. -/
theorem natConcl_provable_infinite : {n | Provable natConcl n}.Infinite := by
  have : {n | Provable natConcl n} = Set.univ := by
    ext n
    simp only [Set.mem_setOf_eq, Set.mem_univ, iff_true]
    exact ⟨[n], rfl⟩
  rw [this]
  exact Set.infinite_univ

/-- **Infinitely many provable statements do not give unbounded difficulty over
    an infinite alphabet.** `natConcl` proves every natural number, yet budget 1
    reaches all of them. So the direction from infinitely many provable
    statements to unbounded difficulty (the `.mpr` of
    `difficulty_unbounded_iff_infinite`, that is `difficulty_unbounded`) needs
    the finite alphabet; it is the one step of the equivalence with content.
    The other direction (`.mp`, `unbounded_imp_infinite`) holds over any
    alphabet. -/
theorem natConcl_infinite_not_unbounded :
    {n | Provable natConcl n}.Infinite ∧
      ¬ ∀ k, ∃ n, Provable natConcl n ∧ ¬ ProvableWithin natConcl k n := by
  refine ⟨natConcl_provable_infinite, fun h => ?_⟩
  obtain ⟨n, -, hn⟩ := h 1
  exact hn (natConcl_provableWithin_one n)

/-! ## "Expand" is about reach, not each increment: the even system -/

/-- The even system: a unary string proves its length when that length is even,
    and proves nothing otherwise. -/
def evenConcl : List Unit → Option ℕ := fun l => if l.length % 2 = 0 then some l.length else none

/-- In the even system, budget `2m + 1` reaches nothing that budget `2m` did not. -/
theorem evenConcl_no_new_at_odd (m n : ℕ) :
    ProvableWithin evenConcl (2 * m + 1) n → ProvableWithin evenConcl (2 * m) n := by
  rintro ⟨π, hπ, hc⟩
  refine ⟨π, ?_, hc⟩
  simp only [evenConcl] at hc
  split_ifs at hc with h
  omega

/-- The even system proves exactly the even numbers. -/
theorem evenConcl_provable_iff (n : ℕ) : Provable evenConcl n ↔ n % 2 = 0 := by
  constructor
  · rintro ⟨π, hc⟩
    simp only [evenConcl] at hc
    split_ifs at hc with h
    simp only [Option.some.injEq] at hc
    omega
  · intro h
    exact ⟨List.replicate n (), by simp [evenConcl, h]⟩

/-- The even system proves infinitely many statements: it satisfies the
    antecedent of the headline theorems. -/
theorem evenConcl_provable_infinite : {n | Provable evenConcl n}.Infinite := by
  refine Set.infinite_of_not_bddAbove fun ⟨b, hb⟩ => ?_
  have := hb (show 2 * (b + 1) ∈ {n | Provable evenConcl n} from
    (evenConcl_provable_iff _).2 (by omega))
  omega

/-- **"Expand" is about reach, not each increment.** The even system is in the
    scope of the headline: it proves infinitely many statements, and for every
    budget some provable statement lies beyond it. Yet at every odd budget
    `2m + 1` the set of statements first reached is empty. The reach grows
    without end; it need not grow at every step. -/
theorem evenConcl_in_scope_but_stalls :
    {n | Provable evenConcl n}.Infinite ∧
      (∀ k, ∃ n, Provable evenConcl n ∧ ¬ ProvableWithin evenConcl k n) ∧
      ∀ m, {n | ProvableWithin evenConcl (2 * m + 1) n ∧ ¬ ProvableWithin evenConcl (2 * m) n} = ∅ := by
  refine ⟨evenConcl_provable_infinite, fun k => difficulty_unbounded evenConcl_provable_infinite k,
    fun m => ?_⟩
  ext n
  simp only [Set.mem_setOf_eq, Set.mem_empty_iff_false, iff_false, not_and, not_not]
  exact evenConcl_no_new_at_odd m n

/-! ## Difficulty can be nothing more than size: the echo system -/

/-- The echo system: statements are bit-strings, and a string `b :: s` proves
    `s`. Every statement is proved by itself with one symbol in front. -/
def echoConcl : List Bool → Option (List Bool)
  | [] => none
  | _ :: l => some l

/-- **In the echo system, a statement's shortest proof is exactly one symbol
    longer than the statement.** No statement is hard relative to its own
    length; difficulty is statement size plus one. -/
theorem echo_provableWithin_iff (k : ℕ) (s : List Bool) :
    ProvableWithin echoConcl k s ↔ s.length + 1 ≤ k := by
  constructor
  · rintro ⟨π, hπ, hc⟩
    cases π with
    | nil => simp [echoConcl] at hc
    | cons b l =>
      simp only [echoConcl, Option.some.injEq] at hc
      subst hc
      simpa using hπ
  · intro h
    exact ⟨true :: s, by simpa using h, rfl⟩

/-- The echo system proves every bit-string: it satisfies the antecedent, so
    `difficulty_unbounded` applies to it, with unbounded difficulty coming
    entirely from unbounded statement size (`echo_provableWithin_iff`). -/
theorem echo_provable_infinite : {s | Provable echoConcl s}.Infinite := by
  have : {s | Provable echoConcl s} = Set.univ := by
    ext s
    simp only [Set.mem_setOf_eq, Set.mem_univ, iff_true]
    exact ⟨true :: s, rfl⟩
  rw [this]
  exact Set.infinite_univ

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (provableWithin_finite)
#check (difficulty_unbounded)
#check (difficulty_unbounded_iff_infinite)
#check (reach_extends_without_end)
#check (schedule_eventually_reaches)
#check (provable_infinite_iff_range_infinite)
#check (bounded_schedule_misses_infinitely_many)
#check (schedule_reaches_all_iff_unbounded)

/-- The constant schedule `5` never reaches the unary statement `6`: a bounded
    schedule freezes the reach although the unary system satisfies the
    antecedent. -/
example : ∀ t : ℕ, ¬ ProvableWithin unaryConcl ((fun _ : ℕ => 5) t) 6 := fun _ h => by
  have := (unary_provableWithin_iff 5 6).1 h; omega

/-- The constant schedule `5` does not reach every unary statement. -/
example : ¬ ∀ n, Provable unaryConcl n → ∃ t, ProvableWithin unaryConcl ((fun _ : ℕ => 5) t) n :=
  fun h => by
    have := (schedule_reaches_all_iff_unbounded unary_provable_infinite (fun _ : ℕ => 5)).1 h 6
    obtain ⟨_, ht⟩ := this
    simp at ht

example : ProvableWithin unaryConcl 5 3 := (unary_provableWithin_iff 5 3).2 (by omega)
example : ¬ ProvableWithin unaryConcl 5 6 := fun h => by
  have := (unary_provableWithin_iff 5 6).1 h; omega

/-- `budget_never_exhausts` is `frontier_infinite` at `k := budget t`, by `rfl`. -/
example {concl : List α → Option S} (hinf : {s | Provable concl s}.Infinite)
    (budget : ℕ → ℕ) (t : ℕ) :
    budget_never_exhausts hinf budget t = frontier_infinite hinf (budget t) := rfl

/-- The echo system is in scope of the headline. -/
example (k : ℕ) : ∃ s, Provable echoConcl s ∧ ¬ ProvableWithin echoConcl k s :=
  difficulty_unbounded echo_provable_infinite k

example : ProvableWithin echoConcl 3 [true, false] := (echo_provableWithin_iff 3 _).2 (by simp)
example : ¬ ProvableWithin echoConcl 2 [true, false] := fun h => by
  have := (echo_provableWithin_iff 2 _).1 h; simp at this

/-- The identity schedule reaches the unary statement `7` at time `7`. -/
example : ∃ t, ProvableWithin unaryConcl (id t) 7 :=
  schedule_eventually_reaches id (fun k => ⟨k, le_rfl⟩) ⟨List.replicate 7 (), by simp [unaryConcl]⟩

end PhysProof.ProofEconomy

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof.ProofEconomy
assert_no_sorry ProvableWithin.provable
assert_no_sorry ProvableWithin.mono
assert_no_sorry reach_mono
assert_no_sorry frontier_antitone
assert_no_sorry unbounded_imp_infinite
assert_no_sorry provable_infinite_iff_range_infinite
assert_no_sorry schedule_eventually_reaches
assert_no_sorry schedule_reach_iUnion
assert_no_sorry provableWithin_finite
assert_no_sorry frontier_infinite
assert_no_sorry difficulty_unbounded
assert_no_sorry difficulty_unbounded_iff_infinite
assert_no_sorry reach_extends_without_end
assert_no_sorry reach_extends_iff_infinite
assert_no_sorry budget_never_exhausts
assert_no_sorry bounded_schedule_misses_infinitely_many
assert_no_sorry schedule_reaches_all_iff_unbounded
assert_no_sorry unary_provableWithin_iff
assert_no_sorry unary_provable_infinite
assert_no_sorry natConcl_provableWithin_one
assert_no_sorry natConcl_provable_infinite
assert_no_sorry natConcl_infinite_not_unbounded
assert_no_sorry evenConcl_no_new_at_odd
assert_no_sorry evenConcl_provable_iff
assert_no_sorry evenConcl_provable_infinite
assert_no_sorry evenConcl_in_scope_but_stalls
assert_no_sorry echo_provableWithin_iff
assert_no_sorry echo_provable_infinite
assert_pure_kernel ProvableWithin.provable
assert_pure_kernel ProvableWithin.mono
assert_pure_kernel reach_mono
assert_pure_kernel frontier_antitone
assert_pure_kernel unbounded_imp_infinite
assert_pure_kernel provable_infinite_iff_range_infinite
assert_pure_kernel schedule_eventually_reaches
assert_pure_kernel schedule_reach_iUnion
assert_pure_kernel provableWithin_finite
assert_pure_kernel frontier_infinite
assert_pure_kernel difficulty_unbounded
assert_pure_kernel difficulty_unbounded_iff_infinite
assert_pure_kernel reach_extends_without_end
assert_pure_kernel reach_extends_iff_infinite
assert_pure_kernel budget_never_exhausts
assert_pure_kernel bounded_schedule_misses_infinitely_many
assert_pure_kernel schedule_reaches_all_iff_unbounded
assert_pure_kernel unary_provableWithin_iff
assert_pure_kernel unary_provable_infinite
assert_pure_kernel natConcl_provableWithin_one
assert_pure_kernel natConcl_provable_infinite
assert_pure_kernel natConcl_infinite_not_unbounded
assert_pure_kernel evenConcl_no_new_at_odd
assert_pure_kernel evenConcl_provable_iff
assert_pure_kernel evenConcl_provable_infinite
assert_pure_kernel evenConcl_in_scope_but_stalls
assert_pure_kernel echo_provableWithin_iff
assert_pure_kernel echo_provable_infinite
end PhysProof.ProofEconomy
-- ============================================================
