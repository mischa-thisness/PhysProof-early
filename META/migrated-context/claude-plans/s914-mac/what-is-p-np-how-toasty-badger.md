# Plan: "The Polynomial Haystack, Compiled" — P versus NP as the bounded verification asymmetry

Session 904 (after the peer window's session 903 closes). Paper #14 in the "X, Compiled" series. Slug `/p-vs-np`, directory `Papers/p-vs-np/`.

## Context

Mischa asked: what is P = NP, how does PhysProof solve it, and produce all necessary proof and experimental evidence plus a rigorous, college-legible academic paper in HTML with canvas figures.

**The honest answer to "how does PhysProof solve it" is: it does not, and nobody has.** P versus NP is open. Under CLAUDE.md Core Principle 5 and AUTONOMY invariant 1, a "proof" of either direction would be fraud, and the honest-count detectors exist to catch exactly that shape. The project already has the right idiom for an open Millennium problem (the Yang-Mills mass gap: typed statements, genuine surrounding theorems, the open core marked openly). This plan delivers everything that CAN be delivered honestly, in that idiom:

1. **An honest, rigorous explanation** of the question at college level: definitions, the theorems that ARE known (P ⊆ NP, Cook–Levin, Ladner, time hierarchy, the three barriers), the physics angle (extended Church–Turing thesis, Aaronson's physical NP-hardness principle, Margolus–Levitin/Lloyd operation budgets, BBBV/Grover), and the current 2025–2026 state (Williams' TIME ⊆ SPACE[√t log t]; the 3-SAT threshold bracket; claimed proofs including a June-2026 arXiv preprint whose "Lean-verified P = NP" rests on six axioms).
2. **A Lean formalization** of what PhysProof can genuinely prove: P and NP defined over Mathlib's `Turing.FinTM2` with `TM2ComputableInPolyTime` (unused by PhysProof until now), P ⊆ NP, the exponential certificate count, finite data cannot fix asymptotics, the random-3-SAT first-moment bound, and the physical brute-force budget arithmetic. The conjecture P ≠ NP is a typed Prop and a permanent-by-design `sorry` with a CANDOR paragraph, closable only alongside a paper revision.
3. **A real computational experiment run on this Mac**: random 3-SAT phase transition (easy–hard–easy around α ≈ 4.27), exponential growth of DPLL search cost with n, and linear verification cost on the same instances; seeded, self-tested, JSON + report, then rational `Measurement` records with a `TestablePrediction` and Popper falsifiers.
4. **The paper**, HTML with `<canvas>` figures drawn from the embedded data, with the series' honesty devices (tier labels, fail-loud self-check against the Lean-pinned numbers, tautology-of-construction disclosure, admissions section).

**Thesis that makes it a PhysProof paper:** session 902's `VerificationAsymmetry.lean` proved the unbounded asymmetry (checking a certificate is computable, searching for one is not). P versus NP is the same asymmetry with a polynomial budget, and the reason it stays open is itself a theorem (Baker–Gill–Solovay: the diagonalization that settles the unbounded case relativizes and cannot settle the bounded one). The paper's self-measurement: the project's own honest-count corpus is a corpus of *certificates* (kernel-accepted proofs) — checking is cheap and mechanical, producing them is the whole cost; and the arXiv "Lean-verified P = NP" preprint is the specimen of the s902 thesis (the checker certifies the proof, nothing certifies the spec: `#print axioms` shows six literature axioms including Cook and Karp).

## Decisions taken (Mischa, 2026-09-10)

- **Coexistence:** wait for the peer window's session 903 to close before touching the repo. Then run this as session 904 on main.
- **Figures:** `<canvas>` inside the paper, with tier labels (KERNEL-CHECKED / MEASURED / COMPUTED, "the kernel has NOT checked this code") and a fail-loud self-check strip. First canvas paper in the series; the CSP allows inline scripts on the raw paper route (`dashboard/src/index.js:52`), no DOMPurify on that path.
- **Deploy:** from the Mac after `make end` (s902 precedent: paced uploads, scoped token in the credential cache), then verify live; push to sourcehut since legion is offline.
- **Autonomy:** creating `PhysProof/Foundations/Complexity/` is a Level-2 action; Mischa's request and plan approval are the authorization. Everything else is Level 1. No Level-3/4 actions (no arXiv, no external communication).

## Step 0 — the wait gate (session 903 is live in window `physproof-alpha-64`)

Session 903 started 21:04 on 2026-09-10 in another Claude window (briefing 21:15, `session_start` 21:22, strategy events on FuelBoundedAgree-BF / road-001 U3a / end-session fixes, commit `a7187cf49`, two locked `wf_954723bd-*` worktrees). Do NOT run `make session`, `make end`, `emit.sh`, `update-sorry.py`, or edit any tracked file until it closes.

Gate condition (poll with the Monitor tool, ~10 min interval, until true):
- `JOURNAL/session-903.md` exists in `git ls-files` (committed by 903's close-out), AND
- the last commit subject starts with `s903`/`session 903` and the activity log carries `session_end | session_903`, AND
- `ListAgents` shows `physproof-alpha-64` idle (or gone), AND
- no `lake`/`lean` processes are running from the main worktree.

Then: revert daemon residue (`git checkout -- .daemon-registry.json .emit-stats-done .sysmetrics.lock JOURNAL/activity.log` and any other state-file noise that is not 903's committed work — check `git status` first and leave 903's uncommitted artifacts alone if any remain; ask before discarding anything that is not daemon residue). Note `.claude/settings.json` was committed by 903 (`a7187cf49`); the clone also carries a local, gitignored `.claude/hooks/auto-emit-build.sh` reconstruction — leave it.

One courtesy message to the peer session via SendMessage when the gate opens is optional; not required since no files are shared.

## Step 1 — `make session` (→ 904) and task seeding

- `make session` (~7 min on this Mac; the `claude -p` narrative is the tail). Read the BRIEF tier of `.session-briefing.md`. Emit one `strategy` event with the session plan (this paper), per the emission protocol.
- `TaskCreate` one task per phase (DIRECTIVES s322): gate → session start → experiment → Lean agents → register-sort + Validation → paper → registration → gates → journal/SVG/heartbeat → `make end` → deploy → verify → memory.
- Route every build through `bash scripts/lake-build.sh <Module>` (`LAKE_QUIET=1`); agents editing Lean use `isolation: "worktree"` (`bash scripts/setup-worktree.sh` first — Darwin clonefile path works since s902).

## Step 2 — the experiment: `scripts/sat-hardness.py` (pure Python; no numpy, no SAT solver installed — verified)

Precedent: `scripts/exposition-channel.py` (seeded, `--self-test`, root-dotfile JSON, `reports/*.md`, Lean `Measurement.source := "scripts/…, seed …"`, `doi := ""`, `lab: "PhysProof (self-measurement)"`).

Design:
- Generator, TWO models, both seeded: **model W (with replacement)** — each clause is three independent uniform literals over the 2n literals (this is exactly the Lean `Formula n m := Fin m → Clause3 n` model, for which `satProb_le : satProb n m ≤ 2^n (7/8)^m` is a theorem); **model D (distinct variables)** — three distinct variables with random signs (the literature model behind 3.52 / 4.2667 / 4.4898). Every Lean `Measurement` is taken from model W; model D feeds only the literature-comparison figure and is labelled as such in the paper. (The design review caught this: the first-moment constants are model-exact only for W.)
- Solver: DPLL with unit propagation and pure-literal elimination, branching on the most frequent unassigned variable; counts `decisions` (branch nodes), `propagations`, `conflicts`; returns SAT with a satisfying assignment or UNSAT. Verifier: `check(assignment, formula)` counting literal evaluations (≤ 3m, exact). Wall-clock per instance is recorded in the JSON only; every Lean Measurement is a dimensionless count or ratio (a time Measurement, if ever wanted, gets `Dimension.time_` in its own theorem).
- Grid (both models unless noted): n ∈ {20, 30, 40, 50, 60}; α ∈ {3.0, 3.4, 3.8, 4.0, 4.1, 4.2, 4.26, 4.3, 4.4, 4.5, 4.6, 4.8, 5.0, 5.5, 6.0}; 200 instances per cell (n ≤ 50), 200 at n = 60 (model W; model D only near-threshold cells); plus the two theorem-backed cells in model W at n = 60: α = 5.5 (m = 330) and α = 7.0 (m = 420), 200 instances each; n = 70 near-threshold cells only if the budget allows. Per-instance decision cap 2·10⁶ recorded as censored. Seed 20260910. Budget ~1–2 h wall; run in the background while the Lean agents work; the Lean Measurements are written from the finished JSON.
- Self-test (`--self-test`): determinism (same seed ⇒ byte-identical JSON summary), DPLL vs brute force on 300 random instances with n ≤ 12 in both models, a hand-written SAT and UNSAT instance, verifier cost = 3m exactly on a satisfying assignment, and a model-W sanity check that the empirical sat fraction at (n=60, α=7.0) is 0 or explained.
- Outputs: `.sat-hardness.json` (tracked root dotfile; per-cell: model, n, α, m, instances, sat count, sat fraction with binomial 2σ (rule of three when k = 0), median/mean/p90 decisions and propagations with the distribution-free order-statistic 95 % CI of the median, median verify cost, censored count) plus derived: crossover α_½ per n (grid-step bracket), scaling fit `log2(median decisions at α=4.26) = a + b·n` with bootstrap CI on b, search/verify ratio per n; `reports/sat-hardness-20260910.md`; `make sat-hardness` target (Level 2 Makefile target — covered by the s837 blanket tooling authorization + this approval).
- Pre-registration (in the script docstring before running; these become the Validation theorems): (P1) easy–hard–easy in model W: for n ≥ 30, median decisions at α = 4.26 exceed those at α = 3.0 and at α = 6.0 (`Measurement.disjointFrom_of_upper_lt_lower` twice); (P2) the theorem-backed `TestablePrediction`: the model-W sat fraction at (n=60, α=5.5) lies in `Set.Icc 0 (85/1000)`, whose upper edge is the kernel-checked `satProb 60 330 ≤ 2^60 (7/8)^330 < 0.085` — discriminating under the Popper gate (a fraction above 0.085 refutes the model-exactness of the generator); (P3) the Popper cell (n=60, α=7.0): expected SAT count 200·2^60(7/8)^420 < 10⁻³ (theorem), so one observed SAT instance has probability < 10⁻³ under the model — recorded as an exact count, not an interval (the design review flagged a 0-count interval as a detector trap); (P4) search/verify ratio at n = 60 ≥ 100 (stated only in the direction the data supports, on propagations as well as decisions). The crossover α_½(n) is recorded DESCRIPTIVELY with its finite-size upward bias explained (Kirkpatrick–Selman scaling) and is NOT tested against the asymptotic bracket [3.52, 4.4898] — a false-consistency theorem would be a fabricated test. Bounds are committed once; `check-bound-widening.py` makes them ratchet-only afterwards.

## Step 3 — Lean modules (4 worktree agents in parallel, then the main session)

**Placement:** new `PhysProof/Foundations/Complexity/` (falls to Layer 3 in `noncomputable-audit.py` by default — noncomputable allowed; do not put anything in `Foundations/ItFromBit/`, which is Layer 1 and gated). Register-sort in `Foundations/Metatheory/`, Measurements in `Validation/` (permanent sorrys must NOT live in `Validation/` or the benchmark's `sorry_free` flips). Every file: `@dashboard` YAML (id/label/phase 10/difficulty/blocks/blockedBy/witness_level/domain: information_theory/desc/relevance/diffRationale/ref/url/links/integrity/findings/contagion/auditDate), `NARRATIVE`, `PLAIN` (confidence + breaks + 80×80 SVG using `var(--…)`), `REFERENCES` (`PAPER:`/`TEXTBOOK:` + url/doi + one-sentence gloss), `set_option autoImplicit false` / `relaxedAutoImplicit false` / `linter.style.longLine false`, `/-! # … -/` module doc, footer `assert_no_sorry` + `assert_pure_kernel` on every sorry-free declaration (permanent sorrys unguarded), `-- @audit type:axiom-trace` + `#print axioms` on headline theorems. Imports go in ONE commented block in `PhysProof.lean` naming the paper and session (orphan-check is a hard gate). Probe-then-promote (s902): every headline statement elaborated in a scratch `lake env lean` file before it enters the module.

The design was validated against the pinned Mathlib by a review agent (every lemma name below was found by grep; the two helpers marked "in-house" have no Mathlib counterpart). Its corrections are already applied here. Import for Module 1: `Mathlib.Computability.TuringMachine.Computable` (which already pulls `Mathlib.Algebra.Polynomial.Eval.Defs`); `TMComputable.lean` is a deprecated shim.

**Agent A — `Complexity/PolyTime.lean` (core EASY ~110 lines; optional machine MEDIUM-HARD ~80 lines; header ~120).**
```lean
abbrev DecisionProblem := List Bool → Bool
def InP (L : DecisionProblem) : Prop :=
  Nonempty (Turing.TM2ComputableInPolyTime (fun x : List Bool => x) (fun b : Bool => [b]) L)
def InNP (L : DecisionProblem) : Prop :=
  ∃ (p : Polynomial ℕ) (V : DecisionProblem), InP V ∧
    ∀ x, L x = true ↔ ∃ u : List Bool, u.length = p.eval x.length ∧ V (x ++ u) = true
theorem InP.toInNP {L} (h : InP L) : InNP L      -- p := 0, V := L, u := []; Polynomial.eval_zero, List.length_eq_zero_iff, List.append_nil
theorem p_subset_np : ∀ L, InP L → InNP L
theorem p_eq_np_iff : (∀ L, InNP L → InP L) ↔ (∀ L, InP L ↔ InNP L)
def PNeNP : Prop := ∃ L, InNP L ∧ ¬ InP L
theorem pNeNP_iff : PNeNP ↔ ¬ (∀ L, InNP L → InP L)   -- simp [not_forall, Classical.not_imp] (fallback not_imp)
```
Verified facts: `TM2ComputableInPolyTime` fields are `tm : FinTM2`, `inputAlphabet : tm.Γ tm.k₀ ≃ Bool`, `outputAlphabet`, `time : Polynomial ℕ`, `outputsFun`; `FinTM2 : Type 1` so `Nonempty` of the structure is fine; no `Fintype` constraint on the structure. Arora–Barak Def 2.1 (certificate length exactly p(|x|), plain concatenation, `k ↦ k + p k` injective) — no separator, no pairing function, no cheating encoding. Design rules from the review: "certificate check is in P" is a clause of the definition, NOT a theorem (it would be conditional-form); complement closure is left OUT and disclosed (Mathlib's `TM2ComputableInPolyTime.comp` is `proof_wanted`); no bridge to `Computable`/`Nat.Partrec`, so no problem is shown outside P — disclosed. Inhabitation (so `InP`/`InNP` have an exhibited member): `constTrueMachine : Turing.FinTM2` (two stacks, pop input until empty, push `true`, halt; `|x| + 1` steps), `constTrueMachine_run` by induction on `x` (`Turing.TM2.step`/`stepAux` equations, `Function.update`, `funext k; cases k <;> rfl`), `constTrueComputable` with `time := Polynomial.X + 1`, `inP_const_true`, `inNP_const_true`. Timeboxed: if it does not close, omit it (no sorry) and say so in "What this paper does not claim". `p_eq_np_iff` has no binders and does not trip conditional-form or vacuous detectors (checked against the scripts' heuristics).

**Agent B — `Complexity/BoundedVerificationAsymmetry.lean` (MEDIUM, ~120 lines + header).** Imports `PolyTime`, `Interpretability.VerificationAsymmetry`, `Mathlib.Analysis.SpecificLimits.Normed`.
```lean
theorem unbounded_verification_asymmetry : … := PhysProof.Interpretability.verification_asymmetry   -- reuse, TegmarkIPAM idiom
theorem certificate_space_card (k : ℕ) : Fintype.card (List.Vector Bool k) = 2 ^ k := by simp [card_vector]
theorem np_witness_iff_vector (V) (k) (x) : (∃ u, u.length = k ∧ V (x ++ u) = true) ↔ ∃ u : List.Vector Bool k, V (x ++ u.1) = true
instance (V) (k) (x) : Decidable (∃ u : List.Vector Bool k, V (x ++ u.1) = true) := Fintype.decidableExistsFintype  -- the bounded cousin of instDecidableFuelBoundedAgree
theorem bounded_search_is_finite (V) (k) (x) : (… iff …) ∧ Fintype.card (List.Vector Bool k) = 2 ^ k
theorem Polynomial.eval_le_mul_pow (p : Polynomial ℕ) : ∃ C d, ∀ n, p.eval n ≤ C * (n + 1) ^ d        -- in-house; Polynomial.induction_on', eval_monomial, Nat.pow_le_pow_left/right
theorem Polynomial.exists_lt_two_pow (p : Polynomial ℕ) (M : ℕ) : ∃ n, M < n ∧ p.eval n < 2 ^ n     -- in-house; tendsto_pow_const_div_const_pow_of_one_lt, eventually_atTop, Nat.cast_lt/push_cast
theorem agree_below_not_determine_growth (N : ℕ) : ∃ f g : ℕ → ℕ, (∀ n ≤ N, f n = g n) ∧
    (∃ p : Polynomial ℕ, ∀ n, f n ≤ p.eval n) ∧ ∀ p : Polynomial ℕ, ∃ n, p.eval n < g n
    -- witnesses f n = n², g n = if n ≤ N then n² else 2^n; disclose them in the docstring
```
The `FuelBoundedAgree` → BF bridge is NOT attempted here (it is the peer session's W1 item; do not collide).

**Agent C — `Complexity/RandomSAT.lean` (MEDIUM-HARD, ~240 lines + header).** Imports `Mathlib.Data.Fintype.BigOperators`, `Mathlib.Analysis.SpecialFunctions.Pow.Real`, `Mathlib.Analysis.SpecialFunctions.Log.Deriv`, `Mathlib.Analysis.Complex.ExponentialBounds`, `Mathlib.Analysis.SpecialFunctions.Exp`, `Mathlib.Order.Filter.AtTopBot.Field`.
```lean
abbrev Literal (n : ℕ) := Fin n × Bool
abbrev Clause3 (n : ℕ) := Literal n × Literal n × Literal n        -- WITH REPLACEMENT (disclosed everywhere)
abbrev Formula (n m : ℕ) := Fin m → Clause3 n
def litTrue (σ : Fin n → Bool) (l : Literal n) : Bool := σ l.1 == l.2
def satisfies σ (c : Clause3 n) : Bool := litTrue σ c.1 || litTrue σ c.2.1 || litTrue σ c.2.2
def Formula.Sat (F : Formula n m) (σ) : Prop := ∀ i, satisfies σ (F i) = true      -- Decidable via unfold; infer_instance
def satisfiable (n m) : Finset (Formula n m) := Finset.univ.filter (fun F => ∃ σ, F.Sat σ)
def satProb (n m : ℕ) : ℚ := (satisfiable n m).card / Fintype.card (Formula n m)
theorem card_Clause3 (n) : Fintype.card (Clause3 n) = (2 * n) ^ 3
theorem falsified_card (σ) : (univ.filter (satisfies σ · = false)).card = n ^ 3   -- image of Fin n × Fin n × Fin n, card_image_of_injective; Bool case-bash (hardest step)
theorem satisfied_card (σ) : (univ.filter (satisfies σ · = true)).card = 7 * n ^ 3 -- card_filter_add_card_filter_not
theorem card_formula (n m) : Fintype.card (Formula n m) = ((2 * n) ^ 3) ^ m
theorem sat_by_card (σ) : (univ.filter (fun F : Formula n m => F.Sat σ)).card = (7 * n ^ 3) ^ m  -- piFinset, Fintype.card_piFinset_const
theorem satisfiable_card_le (n m) : (satisfiable n m).card ≤ 2 ^ n * (7 * n ^ 3) ^ m   -- card_le_card, card_biUnion_le, sum_const
theorem satProb_le (n m) (hn : 0 < n) : satProb n m ≤ 2 ^ n * (7 / 8 : ℚ) ^ m         -- div_le_iff₀, mul_pow, ring_nf, exact_mod_cast
theorem first_moment_tendsto_zero (α : ℝ) (hα : Real.log 2 / Real.log (8/7) < α) :
    Tendsto (fun n : ℕ => (2:ℝ)^n * (7/8:ℝ)^(α * n)) atTop (𝓝 0)                     -- exp_nat_mul, rpow_def_of_pos, exp_add; atTop_mul_const_of_neg; tendsto_exp_atBot.comp
theorem first_moment_n60_alpha55 : (2:ℚ)^60 * (7/8:ℚ)^330 < 85/1000 := by norm_num   -- 0.0840
theorem first_moment_n60_alpha6  : (2:ℚ)^60 * (7/8:ℚ)^360 < 2/1000  := by norm_num   -- 0.00153
theorem first_moment_n60_alpha7  : 200 * ((2:ℚ)^60 * (7/8:ℚ)^420) < 1/1000 := by norm_num  -- 1.0e-4 (the Popper cell)
theorem bracket_consistent : (352/100:ℚ) < 42667/10000 ∧ (42667/10000:ℚ) < 44898/10000 ∧ (44898/10000:ℚ) < 5191/1000 := by norm_num
theorem first_moment_constant_bracket : (519/100:ℝ) < Real.log 2 / Real.log (8/7) ∧ … < 52/10
    -- Real.abs_log_sub_add_sum_range_le (x := 1/8) 6 (six Taylor terms: bracket [5.19087, 5.19092]), Real.log_two_gt_d9/lt_d9, lt_div_iff₀/div_lt_iff₀, linarith
```
ℚ constants (docstring citations; s763 rule: not Measurements): `kkl_lower := 352/100`, `dkmp_upper := 44898/10000`, `mmz_cavity := 42667/10000`, `first_moment_alpha := 5191/1000`. Do NOT `decide` on `satisfiable n m` (Pi-type univ does not reduce; `native_decide` banned). `norm_num` on `7^420` (≈ 355 digits) is fine — precedent `10^125` in `CyclicUniverseTest.lean`. Inline tests: `example : Fintype.card (Clause3 3) = 216`, `example : satProb 1 0 = 1`.

**Agent D — `Complexity/PhysicalSearchBudget.lean` (EASY, ~70 lines + header).** Imports `PhysProof.Foundations.InformationThermodynamics.UltimateLaptop` (reuse `liter_laptop.ops_per_second_ceiling = 54258 * 10 ^ 46`, `UltimateLaptop.lean:256`).
```lean
def universeOps_lloyd2002 : ℚ := 10 ^ 120                -- Lloyd 2002 PRL 88 237901, order of magnitude → ℚ def, not a Measurement
def universeAge_s : ℚ := 4351 * 10 ^ 14                  -- Planck 2018: 13.787 Gyr × 3.15576e7 s
def laptopLifetimeOps : ℚ := liter_laptop.ops_per_second_ceiling * universeAge_s   -- ≈ 2.36e68
theorem two_pow_crossover_universe : (2:ℚ)^398 < 10^120 ∧ (10:ℚ)^120 < 2^399 := by norm_num
theorem brute_force_exceeds_universe (n) (hn : 399 ≤ n) : universeOps_lloyd2002 < 2 ^ n   -- pow_le_pow_right₀
theorem two_pow_crossover_laptop : (2:ℚ)^227 < laptopLifetimeOps ∧ laptopLifetimeOps < 2^228  -- simp only [liter_laptop, …]; norm_num
theorem brute_force_exceeds_laptop_lifetime (n) (hn : 228 ≤ n) : laptopLifetimeOps < 2 ^ n
theorem sqrt_search_exceeds_universe (n) (hn : 798 ≤ n) : universeOps_lloyd2002 < 2 ^ (n / 2)  -- Grover-speed search still exceeds the budget
```
Crossovers verified exactly (2^399 ≈ 1.29·10¹²⁰; 5.4258·10⁵⁰ × 4.351·10¹⁷ ≈ 2.36·10⁶⁸ between 2^227 and 2^228). BBBV optimality stays prose.

**Build order (probe-then-promote):** A core → C counting (`card_Clause3` → `falsified_card` → `satisfied_card` → `sat_by_card` → `satisfiable_card_le` → `satProb_le`) → C numerics (time `norm_num` on `7^420`) → C analysis → C log bracket → B helpers then theorem → D → A machine (timeboxed) → main-session register-sort → detectors → root imports → Validation after the run. Hardest four, in order: `constTrueMachine_run`, `falsified_card`, `Polynomial.exists_lt_two_pow`, `first_moment_constant_bracket`.

**Main session — `Metatheory/PvsNPCompiled.lean` (~500 lines + header, mirrors `TegmarkIPAM.lean` lines 236–309 / 323–460 / 790–955 / 1001–1030 exactly).** Imports Modules A–D and `VerificationAsymmetry`; references `Validation/SATHardnessTest.lean` by name only (TegmarkIPAM's `VericodingTest` precedent), so it builds before the experiment lands. `inductive PvsNPClaim` (24 constructors, docstring `C<n> (<source locator>):`, `deriving DecidableEq, Inhabited, Repr, BEq`), `inductive PvsNPVerdict | provenInHouse | citedTheorem | empiricallyAnchored | selfMeasured | openProblem | permanentGap | outOfScope`, `classifyPvsNPClaim` (aligned arrows; the regression fence comment), 24 `<ctor>_verdict := rfl` exhibits (docstring: claim → verdict, quotation/citation, `Bridge: <name>.`), bridge theorems by reuse, `allPvsNPClaims`, `pvsnp_claims_audit` by `refine ⟨…⟩ <;> decide`, `pvsnpPermanentGaps : List String`, lockstep `example` (openProblem + permanentGap count = gap-list length, by `decide`), inline `#check`s, guards on every sorry-free declaration. Distribution: **11 provenInHouse · 5 citedTheorem · 1 empiricallyAnchored · 2 selfMeasured · 2 openProblem · 1 permanentGap · 2 outOfScope.** Claims: 1 `pSubsetNP` (`p_subset_np`) · 2 `pEqNPIffNPSubsetP` (`p_eq_np_iff`) · 3 `pNeNP` (openProblem) · 4 `cookLevin` (cited: Cook 1971, Levin 1973; mechanized as Isabelle AFP `Cook_Levin` (Balbach 2023) and Coq (Gäher–Kunze ITP 2021); descriptive-complexity Lean library (Senellart) noted) · 5 `karpThreeSat` (cited, Karp 1972) · 6 `modelRobustness` TM2-P = textbook P (cited, Arora–Barak Ch. 1) · 7 `closureProperties` (outOfScope: Mathlib `proof_wanted TM2ComputableInPolyTime.comp`) · 8 `unboundedAsymmetry` (`unbounded_verification_asymmetry`) · 9 `boundedSearchIsFinite` (`bounded_search_is_finite`) · 10 `finiteDataDoesNotFixGrowth` (`agree_below_not_determine_growth`) · 11 `polynomialBelowExponential` (`Polynomial.exists_lt_two_pow`) · 12 `clauseFalsifiedOneEighth` (`falsified_card`, `card_Clause3`) · 13 `firstMomentBound` (`satProb_le`) · 14 `firstMomentThreshold` (`first_moment_tendsto_zero`, `first_moment_constant_bracket`) · 15 `rigorousBracket` (cited: 3.52 Kaporis–Kirousis–Lalas / Hajiaghayi–Sorkin; 4.4898 Díaz–Kirousis–Mitsche–Pérez-Giménez; Ding–Sly–Sun large k) · 16 `cavityPrediction` 4.2667 (outOfScope: non-rigorous physics prediction, Mertens–Mézard–Zecchina) · 17 `thresholdConstantExists` (openProblem) · 18 `easyHardEasy` (empiricallyAnchored, SATHardnessTest) · 19 `firstMomentCellN60` (selfMeasured) · 20 `searchVerifyRatio` (selfMeasured) · 21 `bruteForceExceedsUniverse` · 22 `bruteForceExceedsLaptop` · 23 `groverOptimal` (cited, BBBV 1997) · 24 `physicalNPHardness` (permanentGap). The barriers (BGS/RR/AW), Ladner, time hierarchy, Williams 2025 and the claimed-proof specimen stay in the paper's prose and references (out of the register, to keep the audit honest about what has a Lean anchor). The three permanent sorrys (5-part docstring; within 6 lines after `sorry`: `-- HONEST_OPEN_GAP (p-vs-np). Permanent sorry. Do not discharge.` + `-- REFERENCE:` + `-- NOTE:`):
```lean
theorem p_ne_np_open : PNeNP := by sorry
  -- CANDOR is the OPPOSITE of TegmarkIPAM's: NOT degenerately provable; it is the conjecture on Mathlib's TM2 model.
  -- Closes only with a proof; a proof of P = NP refutes it via pNeNP_iff. Either is a paper revision.
structure PhysicalModel where
  solvesPoly : DecisionProblem → Prop
  extendsP : ∀ L, InP L → solvesPoly L
theorem physical_np_hardness_open :                      -- Aaronson 2005, SIGACT News 36(1), the NP Hardness Assumption
    ∃ (Realizable : PhysicalModel → Prop), (∃ M, Realizable M) ∧
      ∀ M, Realizable M → ∀ L, InNP L → M.solvesPoly L → InP L := by sorry
  -- CANDOR: closes degenerately with Realizable := (∀ L, M.solvesPoly L ↔ InP L) and M := ⟨InP, fun _ h => h⟩;
  -- what the vocabulary cannot express is physical realizability.
theorem three_sat_threshold_constant_open :              -- for THIS (with-replacement) model; Friedgut 1999 gives the sharp
    ∃ αc : ℝ, 0 < αc ∧ ∀ ε > 0,                            -- threshold sequence, Ding–Sly–Sun 2015/2022 the constant for k ≥ k₀; k = 3 open
      Tendsto (fun n : ℕ => (RandomSAT.satProb n ⌊(αc - ε) * n⌋₊ : ℝ)) atTop (𝓝 1) ∧
      Tendsto (fun n : ℕ => (RandomSAT.satProb n ⌊(αc + ε) * n⌋₊ : ℝ)) atTop (𝓝 0) := by sorry
  -- CANDOR: not degenerately provable; the model-equivalence with the distinct-variable literature model is standard but unformalized.
```
Registered straight-line, one command per line, never in a loop (the s902 hook gotcha): `python3 scripts/update-sorry.py <name> --status permanent --tags "honest-open-gap,paper-admission,permanent-by-design,p-vs-np"` ×3 after the sorry scan has created the entries; `make admission-tags` clean both directions. The `/-!` block carries the tautology-of-construction disclosure (the `*_verdict` exhibits are `rfl` by construction); the three sorrys are deliberately unguarded.

**Main session — `Validation/SATHardnessTest.lean` (~200 lines + header; after the run).** `@dashboard` with `domain: information_theory` (the only valid benchmark domain for this — `metamathematics`/`complex_systems` silently fall to `other`), `@experiment` YAML list (one record per Measurement, `lab: "PhysProof (self-measurement)"`, `doi: ""`, `witness_level: intended`), NARRATIVE with FALSIFIERS and HONEST SCOPE paragraphs, PLAIN, REFERENCES with `cited_by:`. Uncertainty conventions stated in the module doc: exact counts → `uncertainty := 0` (put "count" in `experimentName`); medians of integer statistics → value = median, uncertainty = distribution-free order-statistic 95 % CI half-width (ranks ⌊(N − 1.96√N)/2⌋ and N − that + 1), rounded UP to 2 significant figures (hygiene rule); binomial fractions k/N → 2·√(p̂(1−p̂)/N) rounded up to 2 s.f., rule-of-three 3/N when k = 0; crossover → grid-step bracket midpoint, half-step uncertainty widened to the outermost grid point whose binomial CI contains ½. `Dimension.dimensionless` everywhere with a `dimensionless-by-design` comment where prose says "time". Records and theorems: `sat_fraction_n60_alpha55 : Measurement` (model W, k/200 ± 2σ) + `inductive ThreeSatFirstMomentN60Test : Type` + `noncomputable instance : TestablePrediction` with `theoreticalBound := Set.Icc 0 (85/1000)` + `threeSatFirstMomentN60Test_consistent` (`change …; rw [Measurement.consistentWith_Icc_iff]; refine ⟨?_, ?_⟩ <;> simp [m] <;> norm_num`) + `bound_edge_is_theorem_backed : RandomSAT.satProb 60 330 ≤ 85/1000` (from `satProb_le` and `first_moment_n60_alpha55`) — lower edge 0 is a construction floor, said so; if the measured interval does not fit, the honest record is a `¬ consistentWith` theorem (it would mean the generator does not sample the Lean model). Popper cell: `sat_count_n60_alpha7 : Measurement` (exact count), `expectedSatCount_n60_alpha7 : ℚ := 200 * (2^60 * (7/8)^420)`, its `< 1/1000` theorem (from Module C), `markov_falsifier (k) (hk : 1 ≤ k) : expectedSatCount_n60_alpha7 / k < 1/1000` (Markov's inequality cited, not formalized). Easy–hard–easy: three median Measurements at (60, 3.0), (60, 4.26), (60, 6.0), `easy_hard_easy_n60` via `Measurement.disjointFrom_of_upper_lt_lower` twice; the Popper-form theorem `sat_hardness_falsifies_no_transition (T : Prop) (hT : T → median426 ≤ median30) : ¬ T`. Crossover `alpha_half_n60 : Measurement` recorded descriptively (compared to `mmz_cavity`/`dkmp_upper` by whichever of `disjointFrom`/`consistentWith` the numbers support — never forcing the asymptotic bracket). Search/verify: `verifyCost m := 3 * m`; the ratio inequality stated on propagations and decisions in the direction the data supports. `satHardnessAnchoringScope : List String` with exactly three PROVED / MEASURED / NOT CLAIMED entries (NOT CLAIMED: that any finite measurement bears on P vs NP — cite `agree_below_not_determine_growth`; that model W's crossover is the literature threshold) + the `.length = 3 := rfl` fence. Source strings: `"scripts/sat-hardness.py, seed 20260910, model W, 200 instances per cell, commit <sha>"`. Unique unqualified names (prefix `satHardness…`) — the s902 root-import clash. Detector notes from the review: C2b `uncited-measurement` on `doi := ""` is the accepted self-measurement cost; never derive a bound from the measurement's own fields (C4); never set bound = own window (SELF_BANDED_TAUTOLOGY); ≤ 2 s.f. uncertainties.

**Root registration:** ids `poly_time`, `bounded_verification_asymmetry`, `random_sat_first_moment`, `physical_search_budget`, `p_vs_np_compiled`, `sat_hardness_test`; `blockedBy` from imports (`verification_asymmetry`, `ultimate_laptop`, `testable_prediction` exist); dashboard `domain:` `metamathematics` (A, B, register-sort), `combinatorics` (C), `information_theory` (D, Validation). One commented import block in `PhysProof.lean` after the `TegmarkIPAM` line. `check-architecture-layers.py`: all edges lateral within Foundations or into the exempt Validation layer.

## Step 4 — the paper: `Papers/p-vs-np/index.html` (+ `README.md`, `refs.bib`)

Copy the s902 skeleton exactly: doctype/charset/viewport/`<title>The Polynomial Haystack, Compiled — PhysProof</title>`/Google-Fonts links/MathJax pair (byte-identical), the `:root` variable block, counter CSS (`h2` sec counter, `figure` fig counter, `.thm/.defn/.prop`), `.plain` + `.conf`, `.gap`, `.taxonomy`, `.refs`, the `@media(max-width:768px)` line (add `canvas{max-width:100%;height:auto}`). Body order: eyebrow → h1.title → h1.subtitle (thesis sentence) → byline (Mischa · with co-authorship by Claude Fable 5.1) → affil → dateline (`Version 1.0 · 2026-09-1x · session 904 · Lean anchors: …`) → disclaimer ("What this is … takes no position that P ≠ NP is proved; proves nothing about the conjecture") → abstract → toc → sections → ornament → appendices → references.

Sections (draft): 1 The question, in one page (decision problems, "easy to check, hard to find", Sudoku/subset-sum/3-coloring worked examples). 2 Definitions (DTIME, P, NP two ways — verifier and nondeterministic — with the Lean definitions shown beside the textbook ones; why certificate length = p(|x|) and concatenation). 3 What is known (P ⊆ NP with proof; Cook–Levin sketch; Karp; Ladner; NP ⊆ PSPACE ⊆ EXP; time hierarchy ⇒ P ≠ EXP; Williams 2025). 4 Why it is open (relativization, natural proofs, algebrization; what each rules out; GCT; Aaronson's survey). 5 The bounded asymmetry (s902's unbounded theorem → the bounded question; the haystack theorem; finite data cannot fix asymptotics). 6 Physics (extended Church–Turing; Aaronson 2005 — soap bubbles, protein folding, adiabatic gaps; Margolus–Levitin / Lloyd budgets with the in-house theorems; quantum: Shor, BBBV/Grover, BQP vs NP open; Landauer/reversibility caveat). 7 Random 3-SAT: theory (first-moment bound proved; rigorous bracket; cavity 4.2667; Friedgut; Ding–Sly–Sun; the finite-size caveat). 8 The experiment (method, pre-registration, results, figures, what it does and does not show). 9 The register-sort (taxonomy legend + 24-row claims table + tautology-of-construction disclosure). 10 Self-measurement: PhysProof as a certificate corpus (557/657 genuine = checked certificates; the cost is in producing them) and the specimen: the arXiv 2606.03194 preprint — factual: its own §10.3 axiom inventory (Tardos, Maurras, GLS, Cook, Karp, Rao), the `p_equals_np (n) (hn : 5 ≤ n)` signature, definitions not shown; what `#print axioms` would report; how PhysProof's detectors would bucket it (axiom-discharged at best) — no ad hominem, quote and cite only. 11 Three gaps (the `.gap` boxes with CANDOR). 12 Where the analogy breaks. 13 What this paper does not claim (it does not claim P ≠ NP, does not claim the experiment bears on P vs NP, does not claim Cook–Levin is formalized here, does not claim the physical bounds are theorems of physics, does not claim the preprint is wrong — only what it rests on). Appendix A Lean inventory (declaration / module / status). Appendix B Reproduction (`make sat-hardness`, `bash scripts/lake-build.sh …`, `#print axioms`). Appendix C the experiment tables. References (~40: Cook 1971, Karp 1972, Levin 1973, Hartmanis–Stearns 1965, Ladner 1975, BGS 1975, Razborov–Rudich 1997, Aaronson–Wigderson 2008, Williams 2025 STOC, Fortnow 2009 CACM + 2022, Aaronson 2016 survey, Aaronson 2005 SIGACT, Sipser 1992, Gasarch polls, Woeginger's list, Mulmuley–Sohoni, Impagliazzo–Paturi ETH, BBBV 1997, Grover 1996, Shor 1997, Lloyd 2000/2002, Margolus–Levitin 1998, Landauer 1961, Bennett 1973, Mitchell–Selman–Levesque 1992, Kirkpatrick–Selman 1994, Cheeseman et al. 1991, Friedgut 1999, Mézard–Parisi–Zecchina 2002, Mertens–Mézard–Zecchina 2006, Hajiaghayi–Sorkin 2003 / Kaporis et al. 2006 (3.52), Díaz et al. 2009 (4.4898), Ding–Sly–Sun 2015/2022, Franco–Paull 1983, Davis–Putnam 1960 / DPLL 1962, Balbach AFP 2023, Gäher–Kunze ITP 2021, Senellart descriptive-complexity, mathlib4 issue #35366, Arthanari arXiv:2606.03194, Liu–Pass 2020, Gödel's 1956 letter, Arora–Barak).

Canvas figures (inline JS, data embedded as a JSON constant generated from `.sat-hardness.json` by the bundler-adjacent build step or pasted verbatim; each `<figure>` has a `<canvas>` with `role="img"` + full-sentence `aria-label`, a `<noscript>`/fallback caption, a tier label, and a `<!-- LAYOUT -->` comment; draw at devicePixelRatio; read `--ink/--paper/--accent/--green/--red/--blue` from `getComputedStyle` at draw time and redraw on theme change (`matchMedia('(prefers-color-scheme: dark)')` + a MutationObserver on `data-theme`, since the dashboard chrome injects dark overrides)): F1 class inclusion diagram (P ⊆ NP ⊆ PSPACE ⊆ EXP, NP-complete band, Ladner's intermediate region, the "?" — KERNEL-CHECKED only for P ⊆ NP); F2 the haystack: 2^k leaves vs one checked path (COMPUTED); F3 P(sat) vs α per n with the 4.267 line and the [3.52, 4.4898] bracket (MEASURED); F4 median decisions vs α per n, log scale, easy–hard–easy (MEASURED); F5 log2 median decisions vs n at α = 4.26 with the fitted slope and CI (MEASURED + COMPUTED fit); F6 search vs verify cost per n (MEASURED); F7 2^n against the Lloyd budgets with the crossovers n = 399 / 228 marked (KERNEL-CHECKED crossovers); F8 the barriers map (which proof techniques each barrier rules out) (illustration); F9 the asymmetry ladder: unbounded (s902 theorems) → bounded (P vs NP) (illustration); F10 the finite-data theorem: two curves agreeing to N then diverging (KERNEL-CHECKED statement, illustration). Interactive: F3/F4 have an n selector; F5 lets the reader move N to see the "agree below N" theorem.

Self-check strip (top of §8, fail-loud, mirrors `darwinism.js` `selfCheck()`): a `PVSNP_LEAN_PINS` object copied verbatim from the Validation file's rational literals (instances, medians, sat counts, crossover, slope, the crossovers 399/228, the first-moment number 2^60 (7/8)^360 rounded) compared against the embedded data and the JS-recomputed values; every check names the Lean declaration; any mismatch renders a red FAIL banner. Label: "The kernel has NOT checked this JavaScript; it has checked the pinned numbers."

Every `.plain` box ends with `Analogy confidence NN/100 — leaks where …`. `README.md` (Status / Slug / Source / License block; Thesis; Lean anchors table; Figures; Reproduction; What this paper does not claim). `refs.bib` = citation ledger with the provenance comment.

## Step 5 — registration (the s902 checklist, commit `28620fe70` as the model)

1. `scripts/bundle-p-vs-np-paper.js` (copy `bundle-extractable-fraction-paper.js`; strips the Google-Fonts links; keeps MathJax; no FIGURES export) → `dashboard/src/assets/p-vs-np-paper.js`.
2. `dashboard/src/index.js`: import + the 9-line route for `/p-vs-np`.
3. `dashboard/src/html/client-app.js`: append to `PP_PAPERS` (`\\u00b7` escaping).
4. `dashboard/src/lib/site-registry.js`: `SITE_PAGES` entry (`section: 'paper'`, `thesis`).
5. `dashboard/src/html/glossary.js`: terms `p-vs-np`, `np-completeness`, `phase-transition` (h3 + `<!--P:…-->` plain box + technical paragraph) and a Session 904 changelog card.
6. `scripts/check-glossary-coverage.py`: `KNOWN_PAPER_DIRS` += `p-vs-np`, `KNOWN_PAPER_ASSETS` += `p-vs-np-paper`.
7. `scripts/paper-manifests.py`: registry entry (Complexity prefix, `Metatheory.PvsNPCompiled`, `Validation.SATHardnessTest`); run `--emit-asset`.
8. `scripts/lei-audit.py`: `PAPERS` + `ROUTES`.
9. `tests/dashboard-mobile-audit.js`: `CHROME['/p-vs-np']` + `paperItems` regex.
10. `.claude/skills/papers-index/SKILL.md`: description slug list + the long bullet.
11. `Papers/README.md`: HTML-first sentence, bullet, ledger row.
12. `docs/POST-PUBLICATION-PLAN.md`: table row.
13. `CLAUDE.md`: "Fourteen of them … through *The Polynomial Haystack, Compiled* (V1.0, s904)" + the doc-list slug bullet; `docs/QUICKSTART.md` papers count is an AUTO-STATE marker refreshed by `update-doc-state.py` from `PP_PAPERS` (do not hand-edit; land item 3 first).
14. `docs/ARCHITECTURE.md` tree: add the `Foundations/Complexity/` lines (Phase 10).
15. Makefile: `sat-hardness` target.

## Step 6 — gates before commit

- `bash scripts/lake-build.sh` per module, then the full build (`LAKE_QUIET=1`; expect ~10 min incremental).
- `#print axioms` on every headline theorem = exactly `[propext, Classical.choice, Quot.sound]`; no `native_decide`.
- `make honesty` (genuine count rises by the new theorems; 0 silent findings), `make conditional-form-gate`, `make admission-tags`, `make orphan-check`, `make glossary-coverage`, `make name-exists-lint` (every Lean name in the paper must exist), `make dashboard-yaml-lint`, `make check-bounds`, `make integrity` (envcheck reports TIMEOUT on this 18 GB Mac — expected, documented in memory), `python3 scripts/sat-hardness.py --self-test`.
- Paper: `node scripts/bundle-p-vs-np-paper.js` (idempotent), `node scripts/validate-dashboard-js.js`, `node tests/dashboard-smoke.js`, `make mobile-audit` (canvas must paint; landscape phones included), open the HTML locally and check dark mode via the chrome's `data-theme`.
- Emission compliance: ≥ 15 manual activity + 3 thinking + 1 SVG; art rides `explain` (depth 1) so it shows under the default Cognition lens; pass `--plg` explicitly when a message contains `||`.

## Step 7 — close-out

- `JOURNAL/session-904.md` (three acts + reference; Literature via WebSearch; "In plain language" with confidence; "How this connects to the mass gap": the Clay statement is a spec, P vs NP is the other Millennium spec in the tree, both open, both typed).
- `JOURNAL/session-904.svg` (900×300, LAYOUT sketch comment, honesty badge `OPEN` + dashed seam for the conjecture, principle caption) + `session-904.mobile.svg` (460×820).
- Heartbeat 647 via `bash scripts/emit-heartbeat.sh 647 --title "…"` (prepend, PLG marker, an SVG).
- `make end MSG="session 904: The Polynomial Haystack, Compiled — …"` (on main; guards: SVG present, effort audit N/A for new modules, no vacuous cycle). If Phase D skips for a guard, fix the cause rather than override.
- `make deploy` (Mac credential cache + `CF_UPLOAD_CURL_EXTRA` pacing), then `curl -sf https://physproof.thisness.us/p-vs-np | grep '<title>'`, check `/api/state` carries the new nodes, `make sync-srht` / `git push sourcehut main`.
- Memory: update `mac-satellite-session-gotchas.md` with anything new (canvas-in-paper bundling, `Polynomial ℕ` imports), add a `project` note for the paper's open follow-ups (SAT ∈ NP at TM level, Cook–Levin build-queue, K^t bridge).

## Scope explicitly NOT delivered (said in the paper and the journal)

- No proof of P ≠ NP or P = NP; `p_ne_np_open` is a permanent-by-design sorry.
- Cook–Levin, Ladner, time hierarchy, BGS/RR/AW barriers: cited, not formalized (build-queue: `Foundations/Complexity/CookLevin.lean`, ~8 k LOC, model Balbach AFP; `TimeHierarchy.lean` ~3 k LOC).
- SAT ∈ NP at the TM2 level: build-queue `Foundations/Complexity/SATInNP.lean` (~800 LOC, TM2 CNF evaluator).
- The counting first-moment bound lands only if it closes under the effort ladder; the analytic core and the numeric instances land regardless.
- The experiment's asymptotic claims are explicitly non-claims (the finite-data theorem is in the tree for that reason).

## Verification (end-to-end)

1. Full `lake build` clean; `make honesty` shows the new genuine theorems and exactly three new permanent sorrys; `make admission-tags` clean.
2. `python3 scripts/sat-hardness.py --self-test` passes; `.sat-hardness.json` regenerates byte-identically from the seed; the Lean Measurement literals equal the JSON summary (the paper's self-check strip shows all-green).
3. `node tests/dashboard-smoke.js` and `make mobile-audit` green with the new route; the live `/p-vs-np` renders with figures painted, dark mode legible, and `#print axioms` lines in Appendix B match the tree.
4. Dashboard: the fourteen-paper count appears on every tier (`PP_PAPERS.length`), glossary terms resolve, `make glossary-coverage` green.
