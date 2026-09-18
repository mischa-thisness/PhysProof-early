# Brick plan: `sturm_count_of_unreducedTridiagonal` — LANDING plan for the compiled polynomial route

## 0. Status the fleet must know

The brick is **already proved, kernel-checked, and spliced**. Judge-verified artifacts (all under the session scratchpad `/tmp/claude-1000/-home-mischa-projects-PhysProof/7b323a31-12ca-42a2-a9e1-55b5826d099a/scratchpad/`):

| artifact | what it is | judge check |
|---|---|---|
| `sturm-design/polynomial/Z_all.lean` (879 lines, 801 LOC) | the brick + both closings, importing the real `FiniteDimSpectral` | re-run: `EXIT=0`, 3.1 s; axioms `[propext, Classical.choice, Quot.sound]`; no `sorry`/`axiom`/`native_decide` tokens |
| `FiniteDimSpectral_spliced.lean` (2850 lines, md5 `d5016bc35f76d8ededfb538b18e51bbb`) | the real file with the brick inserted after line 1711 and the two open theorems moved below it with one-line bodies | `lake env lean`: **NO errors**, 6.4 s; `assert_no_sorry` + `assert_pure_kernel` pass on `sturm_count_of_unreducedTridiagonal`, `bisectLimit_is_eigenvalue`, `bisectNth_converges_to_ith` in place |
| `splice-sturm-brick.sh` | reproducible splice (line numbers of commit `1df553bf3` = main's file, `diff -q` identical) | produced the file above |
| `spliced.out` | compile log | only 2 warnings, both pre-existing `push_neg` at original lines 363/377 |

Verified facts the fleet may rely on without re-checking: the 61 new declaration names clash with nothing under `PhysProof/` (bash-quoted grep) nor with Mathlib root names; the two open theorems are referenced outside their declarations **only in comments/docstrings** (`PredictionEquivalence.lean:218,316`, in-file 1199/1597/1761), so relocation breaks nothing; downstream importers are exactly `PredictionEquivalence.lean` and `NeuralApproximation.lean`; `.sorry-db` records are list indices 248/249 (`theorem bisectLimit_is_eigenvalue` @1140, `theorem bisectNth_converges_to_ith` @1165, status open, attempts 2).

## 1. Mathematics (one paragraph, for the docstring)

Let `A = H.entries`, `A_k` its `k×k` leading block, `p_k := C((-1)^k) * charpoly(A_k ⊗ ℝ)` so `p_k(t) = det(A_k − t·1) = leadingMinorSeq (A − t•1) k` for every rational `t` (including `k = 0`: `p_0 = 1`). Laplace along the last row then last column gives `p_{k+2} = (a_{k+1} − X) p_{k+1} − b_k² p_k` with `b_k = A k (k+1) ≠ 0` (second clause of `IsUnreducedTridiagonal`; symmetry `H.sym` makes the product a square). Each `p_k` is real-rooted (`Matrix.IsHermitian.charpoly_eq` descended along ℝ→ℂ). Induction carries strictly increasing root vectors `lam : Fin k → ℝ`, `mu : Fin (k+1) → ℝ` with `mu_j < lam_j < mu_{j+1}`; the step uses sign `p_k(mu_i) = (−1)^i`, the recurrence to get sign `p_{k+2}(mu_i) = (−1)^{i+1}`, IVT in each gap, and real-rootedness for the two endpoint roots. Counting: with `L_k(t) := #{roots of p_k < t}`, `sturm_step` proves `L_{k+1}(t) = L_k(t) + [p_k(t)p_{k+1}(t) < 0 ∨ (p_k(t)=0 ∧ p_{k+1}(t)≠0)]` in all three cases; the `(nonzero, 0)` pair contributes 0 and leaves the count unchanged, which is exactly why an eigenvalue at `t` is NOT counted — the strict `<` of `IsSturmCount`. `prefixChanges f n = signChanges f` by `rfl`, and `p_n.roots = map H.isHermitian.eigenvalues univ.val` closes the enumeration.

## 2. Sub-lemmas with Lean statements (all PROVED in Z_all.lean; line numbers refer to it)

Every statement is in terms of the file's real definitions `leadingMinorSeq`, `signChanges`, `countEigsBelow`, `IsSturmCount`, `RatHermitian`, `IsUnreducedTridiagonal`, plus three new defs.

**U1 — definitions + bridge (Z_all 4–66, 77 LOC)**
```lean
def lead {n} (A : Matrix (Fin n) (Fin n) ℚ) (k : ℕ) (hk : k ≤ n) : Matrix (Fin k) (Fin k) ℚ :=
  A.submatrix (Fin.castLE hk) (Fin.castLE hk)
noncomputable def leadR {n} (A) (k) (hk : k ≤ n) : Matrix (Fin k) (Fin k) ℝ := (lead A k hk).map ((↑) : ℚ → ℝ)
noncomputable def leadPoly {n} (A) (k) (hk : k ≤ n) : ℝ[X] := C ((-1 : ℝ) ^ k) * (leadR A k hk).charpoly
theorem submatrix_castLE_one {n k} (hk : k ≤ n) : (1 : Matrix (Fin n) (Fin n) ℚ).submatrix (Fin.castLE hk) (Fin.castLE hk) = 1
theorem leadR_n {n} (A) : leadR A n le_rfl = A.map ((↑) : ℚ → ℝ)
theorem leadPoly_natDegree : (leadPoly A k hk).natDegree = k
theorem leadPoly_leadingCoeff : (leadPoly A k hk).leadingCoeff = (-1) ^ k
theorem leadPoly_ne_zero : leadPoly A k hk ≠ 0
theorem leadingMinorSeq_eq_leadPoly_eval {n} (A) (t : ℚ) (k : Fin (n + 1)) :
  (leadingMinorSeq (A - t • 1) k : ℝ) = (leadPoly A k (by omega)).eval (t : ℝ)
```

**U2 — generic Laplace + three-term recurrence (Z_all 67–187, 75 LOC)**
```lean
theorem det_last_row_two_entries {R} [CommRing R] {k} (M : Matrix (Fin (k+2)) (Fin (k+2)) R)
  (h : ∀ j : Fin (k+2), (j : ℕ) < k → M (Fin.last (k+1)) j = 0) :
  M.det = M (Fin.last (k+1)) (Fin.last (k+1)) * (M.submatrix Fin.castSucc Fin.castSucc).det
        - M (Fin.last (k+1)) ⟨k, by omega⟩ * (M.submatrix Fin.castSucc (Fin.succAbove ⟨k, by omega⟩)).det
theorem det_last_col_single_entry {R} [CommRing R] {k} (N : Matrix (Fin (k+1)) (Fin (k+1)) R)
  (h : ∀ i, i ≠ Fin.last k → N i (Fin.last k) = 0) :
  N.det = N (Fin.last k) (Fin.last k) * (N.submatrix Fin.castSucc Fin.castSucc).det
theorem charmatrix_submatrix (M : Matrix n n R) (e : m → n) (he : Function.Injective e) :
  (Matrix.charmatrix M).submatrix e e = Matrix.charmatrix (M.submatrix e e)
theorem leadR_castSucc / leadR_castSucc_castSucc / succAbove_k_castSucc / succAbove_k_last   -- Fin plumbing
theorem leadR_charpoly_rec {n k} (A) (hA : ∀ i j, A i j = A j i) (htri : IsUnreducedTridiagonal A) (hk : k + 2 ≤ n) :
  (leadR A (k+2) hk).charpoly = (X - C ((A ⟨k+1,_⟩ ⟨k+1,_⟩ : ℚ) : ℝ)) * (leadR A (k+1) _).charpoly
                                 - C ((A ⟨k,_⟩ ⟨k+1,_⟩ : ℚ) : ℝ) ^ 2 * (leadR A k _).charpoly
theorem leadPoly_rec … : leadPoly A (k+2) hk = (C a_{k+1} - X) * leadPoly A (k+1) _ - C (b_k ^ 2) * leadPoly A k _   -- Z_all 675
theorem leadPoly_zero : leadPoly A 0 hk = 1
theorem leadPoly_one : leadPoly A 1 hk = C ((-1:ℝ)^1) * ∏ _j : Fin 1, (X - C ((A ⟨0,_⟩ ⟨0,_⟩ : ℚ) : ℝ))
```

**U3 — sign lemma (Z_all 188–265, 123 LOC)**
```lean
theorem prod_sub_sign_pos (t : ℝ) (s : Multiset ℝ) (hs : ∀ r ∈ s, r ≠ t) :
  0 < (s.map (fun r => t - r)).prod * (-1) ^ Multiset.card (s.filter (fun r => t < r))
theorem eval_sign_of_roots_card (p : ℝ[X]) (hp : Multiset.card p.roots = p.natDegree) (t) (ht : p.eval t ≠ 0) :
  0 < p.leadingCoeff * p.eval t * (-1) ^ Multiset.card (p.roots.filter (fun r => t < r))
theorem card_filter_gt_add_card_filter_lt (p : ℝ[X]) (t) (ht : p.eval t ≠ 0) : …   -- #{>t} + #{<t} = card roots
theorem eval_mul_neg_one_pow_card_lt_pos (p) (k) (hp : card p.roots = p.natDegree) (hdeg : p.natDegree = k)
  (hlc : p.leadingCoeff = (-1)^k) (t) (ht : p.eval t ≠ 0) :
  0 < p.eval t * (-1) ^ Multiset.card (p.roots.filter (fun r => r < t))
```

**U4 — IVT + endpoints (Z_all 266–316, ~50 LOC)**
```lean
theorem exists_root_Ioo (p : ℝ[X]) {a b} (hab : a < b) (h : p.eval a * p.eval b < 0) : ∃ x ∈ Set.Ioo a b, p.eval x = 0
theorem exists_root_lt_of_sign (p) (hp : card p.roots = p.natDegree) (c) (hc : p.leadingCoeff * p.eval c * (-1) ^ p.natDegree < 0) : ∃ x < c, p.eval x = 0
theorem exists_root_gt_of_sign (p) (hp) (c) (hc : p.leadingCoeff * p.eval c < 0) : ∃ x, c < x ∧ p.eval x = 0
```
(no `Polynomial.tendsto_*` asymptotics; endpoints come from real-rootedness.)

**U5 — signChanges as a prefix count (Z_all 317–346, ~30 LOC)**
```lean
def flagB (a b : ℚ) : Bool := a * b < 0 || (a == 0 && b != 0)
def prefixChanges {n} (f : Fin (n+1) → ℚ) (k) (hk : k ≤ n) : ℕ :=
  (List.finRange k).countP fun i => flagB (f ⟨i.val, by omega⟩) (f ⟨i.val + 1, by omega⟩)
theorem prefixChanges_n : prefixChanges f n le_rfl = signChanges f := rfl
theorem prefixChanges_zero : prefixChanges f 0 _ = 0 := rfl
theorem prefixChanges_succ (hk : k+1 ≤ n) : prefixChanges f (k+1) hk = prefixChanges f k _ + (if flagB (f ⟨k,_⟩) (f ⟨k+1,_⟩) then 1 else 0)
theorem flagB_iff_cast (a b : ℚ) : flagB a b = true ↔ ((a:ℝ) * (b:ℝ) < 0 ∨ ((a:ℝ) = 0 ∧ (b:ℝ) ≠ 0))
theorem countEigsBelow_eq_prefixChanges (A) (t) : countEigsBelow A t = prefixChanges (leadingMinorSeq (A - t • 1)) n le_rfl := rfl
```

**U6 — real-rootedness from Hermitian (Z_all 347–385, ~47 LOC)**
```lean
theorem charpoly_real_of_isHermitian {k} (MR : Matrix (Fin k) (Fin k) ℝ) (hH : (MR.map (fun r : ℝ => (r : ℂ))).IsHermitian) :
  MR.charpoly = ∏ i, (X - C (hH.eigenvalues i))
theorem roots_charpoly_real_of_isHermitian … : MR.charpoly.roots = Multiset.map hH.eigenvalues Finset.univ.val
theorem charpoly_real_roots_card … : Multiset.card MR.charpoly.roots = MR.charpoly.natDegree
theorem isHermitian_of_symm (M : Matrix (Fin k) (Fin k) ℚ) (hM : ∀ i j, M i j = M j i) :
  ((M.map ((↑) : ℚ → ℝ)).map (fun r : ℝ => (r : ℂ))).IsHermitian
-- at k = n: `charpoly_real_of_isHermitian H.toRealMatrix H.isHermitian` typechecks verbatim (example at Z_all 382)
```

**U7 — factorisation from distinct roots + counting combinatorics (Z_all 386–511, ~110 LOC)**
```lean
theorem eq_C_mul_prod_of_distinct_roots (p : ℝ[X]) {m} (f : Fin m → ℝ) (hf : Function.Injective f)
  (hroots : ∀ j, p.eval (f j) = 0) (hdeg : p.natDegree = m) (hp : p ≠ 0) : p = C p.leadingCoeff * ∏ j, (X - C (f j))
theorem roots_C_mul_prod (c : ℝ) (hc : c ≠ 0) (f : Fin m → ℝ) : (C c * ∏ j, (X - C (f j))).roots = Multiset.map f Finset.univ.val
theorem card_filter_map_eq (f) (t) : Multiset.card ((Multiset.map f Finset.univ.val).filter (fun r => r < t)) = (Finset.univ.filter (fun j => f j < t)).card
theorem card_filter_le_le_of_interlace (lam : Fin k → ℝ) (mu : Fin (k+1) → ℝ) (hint : ∀ j, mu j.castSucc < lam j ∧ lam j < mu j.succ) (t) :
  (univ.filter (fun j => lam j ≤ t)).card ≤ (univ.filter (fun i => mu i < t)).card                      -- I3
theorem card_filter_le_le_succ_of_interlace … : (univ.filter (fun i => mu i ≤ t)).card ≤ (univ.filter (fun j => lam j < t)).card + 1   -- I4
theorem card_filter_le_eq_succ_of_eq (f) (hf : Injective f) (j₀) : #{f j ≤ f j₀} = #{f j < f j₀} + 1
theorem card_filter_le_eq_of_ne (f) (t) (ht : ∀ j, f j ≠ t) : #{f j ≤ t} = #{f j < t}
theorem card_filter_lt_mu_eq (lam mu) (hlam) (hmu : StrictMono mu) (hint) (i : Fin (k+1)) : (univ.filter (fun j => lam j < mu i)).card = (i : ℕ)
```

**U8 — packaging (Z_all 512–569, ~50 LOC)**
```lean
theorem strictMono_of_uniform' (mu : Fin (k+1) → ℝ) (P : ℝ → Prop)
  (ex : ∀ i : Fin (k+2), ∃ x, P x ∧ (∀ i' : Fin (k+1), i'.succ ≤ i → mu i' < x) ∧ (∀ i', i ≤ i'.castSucc → x < mu i')) :
  ∃ nu : Fin (k+2) → ℝ, StrictMono nu ∧ (∀ i, P (nu i)) ∧ ∀ i : Fin (k+1), nu i.castSucc < mu i ∧ mu i < nu i.succ
theorem slot_cases (i : Fin (k+2)) : i = 0 ∨ (∃ m : Fin k, i = m.succ.castSucc) ∨ i = Fin.last (k+1)
theorem lam_ne_mu (hmu : StrictMono mu) (hint) (j) (i) : lam j ≠ mu i
```

**U9 — interlacing core + induction (Z_all 570–736, ~180 LOC)**
```lean
theorem interlace_step_core (k) (p q r : ℝ[X]) (a b : ℝ) (hb0 : b ≠ 0) (hrec : r = (C a - X) * q - C (b ^ 2) * p)
  (hp_deg : p.natDegree = k) (hp_lc : p.leadingCoeff = (-1)^k) (hr_deg : r.natDegree = k+2) (hr_lc : r.leadingCoeff = (-1)^(k+2))
  (hr_ne : r ≠ 0) (hr_split : card r.roots = r.natDegree) (lam : Fin k → ℝ) (mu : Fin (k+1) → ℝ) (hlam : StrictMono lam) (hmu : StrictMono mu)
  (hpk : p = C ((-1:ℝ)^k) * ∏ j, (X - C (lam j))) (hpk1 : q = C ((-1:ℝ)^(k+1)) * ∏ j, (X - C (mu j)))
  (hint : ∀ j, mu j.castSucc < lam j ∧ lam j < mu j.succ) :
  ∃ nu : Fin (k+2) → ℝ, StrictMono nu ∧ r = C ((-1:ℝ)^(k+2)) * ∏ j, (X - C (nu j)) ∧ ∀ i : Fin (k+1), nu i.castSucc < mu i ∧ mu i < nu i.succ
def InterlaceData (A) (k) (hk : k + 1 ≤ n) : Prop := ∃ (lam : Fin k → ℝ) (mu : Fin (k+1) → ℝ), StrictMono lam ∧ StrictMono mu ∧
  leadPoly A k _ = C ((-1:ℝ)^k) * ∏ j, (X - C (lam j)) ∧ leadPoly A (k+1) hk = C ((-1:ℝ)^(k+1)) * ∏ j, (X - C (mu j)) ∧
  ∀ j : Fin k, mu j.castSucc < lam j ∧ lam j < mu j.succ
theorem interlace_base / interlace_step
theorem interlace_all (A) (hA : ∀ i j, A i j = A j i) (htri : IsUnreducedTridiagonal A) : ∀ k, (hk : k + 1 ≤ n) → InterlaceData A k hk
```

**U10 — the local Sturm identity (Z_all 739–815, 76 LOC)**
```lean
theorem sturm_step (k) (p q : ℝ[X]) (lam : Fin k → ℝ) (mu : Fin (k+1) → ℝ) (hlam : StrictMono lam) (hmu : StrictMono mu)
  (hpk : p = C ((-1:ℝ)^k) * ∏ j, (X - C (lam j))) (hpk1 : q = C ((-1:ℝ)^(k+1)) * ∏ j, (X - C (mu j)))
  (hint : ∀ j, mu j.castSucc < lam j ∧ lam j < mu j.succ)
  (hp_deg : p.natDegree = k) (hp_lc : p.leadingCoeff = (-1)^k) (hq_deg : q.natDegree = k+1) (hq_lc : q.leadingCoeff = (-1)^(k+1)) (t : ℝ) :
  Multiset.card (q.roots.filter (fun r => r < t)) = Multiset.card (p.roots.filter (fun r => r < t)) +
    (if (p.eval t * q.eval t < 0 ∨ (p.eval t = 0 ∧ q.eval t ≠ 0)) then 1 else 0)
```

**U11 — THE BRICK + closings (Z_all 816–869, ~56 LOC)**
```lean
theorem sturm_count_of_unreducedTridiagonal {n : ℕ} (H : RatHermitian n) (htri : IsUnreducedTridiagonal H.entries) :
  IsSturmCount H.entries H.isHermitian.eigenvalues
-- body: intro t; rw [countEigsBelow_eq_prefixChanges]; induction on k ≤ n of
--   prefixChanges (leadingMinorSeq (H.entries - t•1)) k hk = card ((leadPoly H.entries k hk).roots.filter (· < t))
--   via prefixChanges_succ, interlace_all, sturm_step, if_congr + flagB_iff_cast + leadingMinorSeq_eq_leadPoly_eval;
--   then roots of leadPoly n = map H.isHermitian.eigenvalues univ.val (leadR_n + roots_charpoly_real_of_isHermitian H.toRealMatrix H.isHermitian); card_filter_map_eq.
theorem bisectLimit_is_eigenvalue {n} (H : RatHermitian n) (hn : 0 < n) (htri : IsUnreducedTridiagonal H.entries) (i : Fin n) :
  (H.computableEigenvalues hn i).toReal ∈ spectrum ℝ (H.toRealMatrix) :=
  bisectLimit_is_eigenvalue_of_sturm H hn i (sturm_count_of_unreducedTridiagonal H htri)
theorem bisectNth_converges_to_ith {n} (H : RatHermitian n) (hn : 0 < n) (htri : IsUnreducedTridiagonal H.entries) (i : Fin n)
  (eigenvalues_sorted : Fin n → ℝ) (hsorted : Monotone eigenvalues_sorted) (hspec : ∀ j, eigenvalues_sorted j ∈ spectrum ℝ (H.toRealMatrix))
  (hcount : ∀ j, Finset.card (Finset.univ.filter (fun k => eigenvalues_sorted k ≤ eigenvalues_sorted j)) = j.val + 1) :
  (H.computableEigenvalues hn i).toReal = eigenvalues_sorted i :=
  bisectNth_converges_to_ith_of_sturm H hn i eigenvalues_sorted hsorted hspec hcount (sturm_count_of_unreducedTridiagonal H htri)
```

## 3. Dependency DAG
```
U1 ──┬──────────────────────────────┐
U2 (needs U1) ──────────────────────┤
U3 ──┬── U4 (needs U3) ─────────────┤
U6 ─────────────────────────────────┼── U9 (needs U1,U2,U3,U4,U6,U7,U8) ──┐
U7 ─────────────────────────────────┤                                     ├── U11 (needs U1,U5,U6,U7,U9,U10)
U8 ─────────────────────────────────┼── U10 (needs U3,U7,U8) ─────────────┘
U5 ─────────────────────────────────┘
```
Parallel groups if re-derived/reviewed independently: **G1** = {U1, U3, U5, U6, U7, U8} (no upstream); **G2** = {U2 (hyp: U1 defs), U4 (hyp: eval_sign_of_roots_card)}; **G3** = {U9, U10} (each takes its G1/G2 upstream as `variable … include`); **G4** = U11. Integration order = U1, U3, U5, U6, U7, U8, U2, U4, U9, U10, U11 — which is exactly the textual order of Z_all.lean, so integration = concatenation.

## 4. Landing procedure (this is the actual work; ~1 agent, ~1 hour, no proof search)

1. **On `main`, in the primary checkout** (never the verify worktree), run `scratchpad/splice-sturm-brick.sh PhysProof/Foundations/ComputableAnalysis/FiniteDimSpectral.lean scratchpad/sturm-design/polynomial/Z_all.lean /tmp/out.lean` and `diff` against `scratchpad/FiniteDimSpectral_spliced.lean` (md5 `d5016bc3…`) — must be identical — then copy over the real file. The brick lands as `section SturmBrick / open Polynomial / … / end SturmBrick` after line 1711 (`assert_pure_kernel bisectNth_converges_to_ith_of_sturm`), so the file-wide namespace never sees `X`/`C`.
2. **Docstrings**: rewrite the `**S1**…**S13**`/`**S6'**`/`**S7-core**` design-panel labels into file-style prose; keep the `example : IsUnreducedTridiagonal pathTridiag3` non-vacuity witness. Update the NOTE lines at (original numbering) 1138–1139 and 1164 (“only (i) remains”) and the prose at 1667 (“Once brick (i) proves…”) to say the brick landed; update the two comment references in `PredictionEquivalence.lean:218` and `:316` (“sorry'd in / blocked on bisectNth_converges_to_ith”).
3. **Build gate**: `scripts/lake-build.sh PhysProof.Foundations.ComputableAnalysis.FiniteDimSpectral`, then the two importers `…PredictionEquivalence` and `…NeuralApproximation`, then full `lake build`.
4. **Honesty gates**: `make conditional-form`, `make axiom-discharge`, `make exfalso` (two `exfalso` calls in `interlace_step_core` close genuine `Fin` contradictions — `i'.succ ≤ 0` and `Fin.last ≤ castSucc`; if the detector flags them, replace with `absurd`/`omega` rather than whitelisting), `make integrity`.
5. **Records**: never edit `.sorry-db` by hand — `make end` flips records 248/249 to done; write attempt-log entries (`python3 scripts/attempt-log.py bisectLimit_is_eigenvalue …` and `… bisectNth_converges_to_ith …`) naming the route and the probe dir; `git add` nothing new (the brick is in an existing file); commit with `git commit -- <paths>`.
6. **Emit/journal** per OPERATIONS.md (session_end via `make end`, PLG on cognitive emits).

## 5. What the other routes contribute (not to this brick)

- Matrix S8/S9 (`finrank_le_countLt_of_isNegSubspace`, `exists_isNegSubspace_finrank_eq_countLt`, `countLt_interlace`) or inertia S8 (`sigNeg_submatrix_castSucc_le` via Mathlib's root-level `sigPos`/`sigNeg`) give weak Cauchy interlacing for **every** Hermitian matrix. That is the ingredient needed to retire the private axiom `countEigsBelow_eq_spectrum_count` (line 591, `hminors` form) as a theorem — the inertia planner priced it at +40 LOC on top of ~350 LOC of K1/K2 machinery. File as a separate proposal; do not bundle with this landing.