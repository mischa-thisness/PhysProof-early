# pexp-803-01 batch A — docstring factual-claim audit

**Date:** 2026-08-09 · **Scope:** 10 named Lean docstring/comment sites · **Mode:** READ-ONLY (no repo edits outside this file)

Method: repo-internal claims checked by `grep`/`Read`/`git`/`.sorry-db`; published-value claims
checked against the named edition's primary source via WebSearch/WebFetch. Where the named
edition's primary table could not be reached, the site is graded `UNCHECKABLE` with the blocker
stated — a value matching a *different* edition is not evidence about a claim that names an edition.

## Summary table

**Result: 7 ACCURATE · 3 DEFECTIVE · 0 UNCHECKABLE.**

| # | Site | Verdict | Decisive false claim (if any) |
|---|------|---------|-------------------------------|
| 1 | `Foundations/Metatheory/Soundness.lean:254` (`IsDefEq.uniq`) | **DEFECTIVE** | "Lean4Lean master remains on `leanprover/lean4:v4.29.0`" — master is on `v4.33.0-rc2` (bumped 2026-08-04); referent `Lean4Lean.Theory.Typing.Uniq.IsDefEq.uniq` does not exist |
| 2 | `Foundations/Metatheory/Soundness.lean:304` (`typeCheck_sound`) | ACCURATE | — |
| 3 | `Foundations/Pregeometry/BenincasaDowkerAction.lean:164` (`glaserCoefficient`) | ACCURATE | — |
| 4 | `Foundations/QuantumDarwinism/NonlocalRealism.lean:134` (`wheeler_bit_not_hidden_variable`) | ACCURATE | — |
| 5 | `Physics/QFT/Axioms/LCQFT.lean:388` (`haagKastler_..._unconditional`) | **DEFECTIVE** | "'spacelike separated' cannot be expressed at this layer at all … it has nowhere to live" — `def SpacelikeSeparated` sits 118 lines above in the same file |
| 6 | `Validation/ParticlePhysics/AsymptoticFreedomTest.lean:183` (`alpha_s_tau`) | ACCURATE | — |
| 7 | `Validation/ParticlePhysics/GUTTest.lean:152` (`weak_mixing_angle_pdg`) | ACCURATE | — |
| 8 | `Validation/ParticlePhysics/HiggsTest.lean:359` (`fermiConstant_GeVm2`) | ACCURATE | — |
| 9 | `Validation/ParticlePhysics/QCDTest.lean:147` (`strong_coupling_mz`) | ACCURATE | — |
| 10 | `Validation/ParticlePhysics/TopQuarkTest.lean:183` (`top_mass_world`) | **DEFECTIVE** | "the 2024 top-quark review's own headline average is 172.56 ± 0.31" — that is the PDG **2025 Listings** value; no PDG top-quark review of any edition contains it |

**Shape of the result.** The three defects are *not* in the numbers the Lean kernel consumes — every `Measurement` literal audited (α_s at m_τ and M_Z, sin²θ_W, G_F, m_t) matches its named edition's primary table exactly. All three defects are in *supporting prose*: two stale upstream-state claims and one cross-wired edition attribution. The five PDG provenance blocks, which are the most claim-dense in the batch, went 4/5 — and the one failure is a fine-print aside, not the cited value.

---

## Site 1 — `PhysProof/Foundations/Metatheory/Soundness.lean:254` (`IsDefEq.uniq` docstring)

### Claims extracted

| # | Claim | Source it is checkable against |
|---|-------|-------------------------------|
| 1.1 | Type uniqueness is "Listed as a conjecture in the original Carneiro paper (arXiv:2403.14064, Conjecture 2.7)" | the paper |
| 1.2 | "Lean4Lean master (commit 9e068dc, 2026-04-13) now has a proof" | lean4lean repo |
| 1.3 | "Lean4Lean master remains on `leanprover/lean4:v4.29.0`" | `lean-toolchain` on lean4lean master |
| 1.4 | "PhysProof uses `v4.30.0-rc1`" | this repo's `lean-toolchain` |
| 1.5 | "The upstream repo exposes the branches `{bitvec_example, cpp2025, cpp2026, itp2024, logrel, master, types2025, v4.27.0-rc1}` with no v4.30 line" | GitHub branch list |
| 1.6 | "The adapter layer … laid down in `PhysProof/Foundations/Metatheory/Lean4LeanAdapter.lean`"; discharge target `Lean4LeanAdapter.uniq_through_adapter` | this repo |
| 1.7 | Referent is "Lean4Lean's `Lean4Lean.Theory.Typing.Uniq.IsDefEq.uniq`" | lean4lean source tree |
| 1.8 | "the pre-s647 conclusion fixed the universe to the placeholder `VExpr.sort (.param 0)`" | this repo's git history |
| 1.9 | "This matches Lean4Lean's IsDefEq.uniq (which concludes defeq at SOME type, `IsDefEqU`) composed with isType" | upstream statement |
| 1.10 | Discharge "blocked on (i) no v4.30 Lean4Lean branch yet" | lean4lean repo |

### Evidence

- **1.1 HOLDS.** arXiv:2403.14064v3, Conjecture 2.7 reads verbatim: *"If Γ⊢e:α and Γ⊢e:β, then Γ⊢α≡β:𝖴ℓ for some ℓ."* That is unique typing, stated as a conjecture.
- **1.4 HOLDS.** `/home/mischa/projects/PhysProof/lean-toolchain` = `leanprover/lean4:v4.30.0-rc1`.
- **1.6 HOLDS.** `Lean4LeanAdapter.lean` exists (16 928 bytes); `uniq_through_adapter` is declared at line 280 (as an `axiom`).
- **1.3 FALSE.** `https://raw.githubusercontent.com/digama0/lean4lean/master/lean-toolchain` returns **`leanprover/lean4:v4.33.0-rc2`**. The master commit feed shows `chore: bump Lean toolchain to v4.32.2 (#30)` and `chore: bump Lean toolchain to v4.33.0-rc2 (#34)` both dated **2026-08-04** — five days before this audit. Lean4Lean master does not "remain on v4.29.0."
- **1.10 FALSE (consequentially).** The stated blocker is "no v4.30 Lean4Lean branch yet." Master is now *past* v4.30 (v4.33.0-rc2). The blocker as written no longer describes upstream.
- **1.5 FALSE as an enumeration.** The live branch list is `{arena, arena-v4.26.0, arena-v4.27.0-rc1, arena-v4.29.0, bitvec_example, cpp2025, cpp2026, itp2024, logrel, master, types2025, v4.27.0-rc1}` — twelve, not the eight listed. The four `arena*` branches are absent from the docstring's set. (The sub-clause "with no v4.30 line" is still literally true of the *branch* names, but is misleading given 1.3.)
- **1.7 FALSE.** There is no `Lean4Lean/Theory/Typing/Uniq.lean` (404) and no `Lean4Lean.Theory.Typing.Uniq` namespace. The directory listing of `Lean4Lean/Theory/Typing/` on master is `{Basic, ChurchRosser, Env, EnvLemmas, HeadReduction, InductiveLemmas, Injectivity, Lemmas, Meta, Pattern, QuotLemmas, Strong, UniqueTyping}.lean`. The theorem lives in **`UniqueTyping.lean`**, in namespace **`Lean4Lean.VEnv`**, i.e. `Lean4Lean.VEnv.IsDefEq.uniq`.
- **1.2 PARTLY CONFIRMED, hash unverified.** `UniqueTyping.lean` on master does declare a *proved* (tactic-`by`, not `sorry`) theorem:
  `theorem IsDefEq.uniq (henv : VEnv.WF env) (hΓ : OnCtx Γ (env.IsType U)) (h1 : Γ ⊢ e₁ ≡ e₂ : A) (h2 : Γ ⊢ e₂ ≡ e₃ : B) : ∃ u, Γ ⊢ A ≡ B : .sort u`.
  So "master now has a proof" holds. The specific commit `9e068dc` / date `2026-04-13` could not be verified (GitHub API returned 401 Bad credentials for both `gh` and unauthenticated fetch); not counted against the site.
- **1.9 IMPRECISE.** Upstream's conclusion is `∃ u, Γ ⊢ A ≡ B : .sort u` — defeq at a common **sort**, which is what PhysProof's restated axiom concludes, so the *conclusion* shape does match. But the docstring glosses it as "`IsDefEqU`" (defeq at *some type*), which is a different upstream predicate. More materially: upstream carries two well-formedness hypotheses (`henv : VEnv.WF env`, `hΓ : OnCtx Γ (env.IsType U)`) that PhysProof's `axiom IsDefEq.uniq` does not; the PhysProof axiom is therefore *strictly stronger* than the upstream theorem it claims to "match", so a mechanical discharge through the named adapter is not in fact available at the stated shape.
- **1.8 not independently re-verified** (git-history claim about a prior revision; the current statement does use an existential `∃ u : VLevel` rather than `.param 0`, consistent with the note). Not load-bearing for the verdict.

### Verdict: **DEFECTIVE**

Decisive false claim: **"Lean4Lean master remains on `leanprover/lean4:v4.29.0`"** — master is on `v4.33.0-rc2` (bumped 2026-08-04), which also voids the stated blocker "no v4.30 Lean4Lean branch yet." Secondarily, the named referent `Lean4Lean.Theory.Typing.Uniq.IsDefEq.uniq` does not exist (it is `UniqueTyping.lean`, namespace `Lean4Lean.VEnv`), the branch enumeration is four branches short, and the "matches upstream" claim drops upstream's two well-formedness hypotheses.

---

## Site 2 — `PhysProof/Foundations/Metatheory/Soundness.lean:304` (`typeCheck_sound` docstring)

### Claims extracted

| # | Claim | Checkable against |
|---|-------|-------------------|
| 2.1 | Soundness of the fuel-bounded typechecker "is the central result of Lean4Lean" | arXiv:2403.14064 |
| 2.2 | "The proof is compositional: each function in the typechecker (`inferType`, `whnf`, `isDefEqCore`) is verified against its specification independently, then composed" | arXiv:2403.14064 §4 |
| 2.3 | "Reference: arXiv:2403.14064, Section 4 (Methods.WF, inferLambda.WF)" | the paper |
| 2.4 | "PhysProof's local `typeCheck` stub always returns `.outOfFuel`" | this repo |
| 2.5 | Therefore the hypothesis `typeCheck env decl fuel = .accepted` "is currently vacuous — the axiom is trivially satisfiable" | this repo |
| 2.6 | Discharge route "combining `closedN'_through_adapter` + `isType_through_adapter`" | `Lean4LeanAdapter.lean` |

### Evidence

- **2.3 HOLDS.** arXiv:2403.14064v3 §4 is titled **"Verifying the algorithm"**, and both identifiers appear there: `Methods.WF` as the well-formedness specification for the typechecker's methods, `inferLambda.WF` as the correctness theorem for lambda-term inference.
- **2.1 / 2.2 HOLD** at the level of the paper's own framing: the paper's stated contribution is a verified external checker for Lean, verified per-method against a specification and composed (`Methods.WF` is exactly the per-method well-formedness bundle).
- **2.4 HOLDS.** `PhysProof/Foundations/Metatheory/VExpr.lean:351`:
  `def typeCheck (_env : VEnv) (_decl : VConstant) (_fuel : Nat) : TypeCheckResult := .outOfFuel` — constant, all binders discarded.
- **2.5 HOLDS.** `TypeCheckResult` (VExpr.lean:333) has three distinct constructors `accepted | rejected (reason : String) | outOfFuel`; since `typeCheck` is definitionally `.outOfFuel`, the hypothesis `typeCheck … = .accepted` is uninhabited, so the axiom is trivially satisfiable. The docstring names this against itself, which is the honest reading.
- **2.6 HOLDS as a naming claim.** `Lean4LeanAdapter.lean` declares `closedN'_through_adapter` (line 297) and `isType_through_adapter` (line 329). (Both are themselves `axiom`s, so the "discharge" would be axiom-to-axiom; but the docstring only claims these are the combination route, and it names them correctly.)

No false checkable claim found. Note that this block deliberately does **not** repeat site 1's stale upstream-version claims — its Lean4Lean references are to the paper, which is stable.

### Verdict: **ACCURATE**

---

## Site 3 — `PhysProof/Foundations/Pregeometry/BenincasaDowkerAction.lean:164` (`glaserCoefficient` docstring)

### Claims extracted

| # | Claim | Checkable against |
|---|-------|-------------------|
| 3.1 | The coefficients are "from Glaser (2014) *A closed form expression for the causal set d'Alembertian*" | the paper's title/year |
| 3.2 | "valid for all dimensions d >= 1 and layer index i >= 1" | Glaser 2014 / Dowker–Glaser Table 1 |
| 3.3 | The even-d formula `C_i^{(d)} = Σ_{j=0}^{i-1} C(i-1,j)(-1)^j Γ(d(j+1)/2+2)/(Γ(d/2+2)Γ(dj/2+1))` | arXiv:2412.14036 |
| 3.4 | The odd-d formula `… Γ(d(j+1)/2+3/2)/(Γ((d+3)/2)Γ(dj/2+1))` | arXiv:2412.14036 |
| 3.5 | "The formula (from arXiv:2412.14036, confirmed against Dowker-Glaser Table 1)" — i.e. 2412.14036 is a source that carries this formula | the paper |
| 3.6 | "For i = 0, returns 0 (no layer 0 in the d'Alembertian)" | the Lean def + the literature's `B^(d)` sum range |
| 3.7 | "C_1^{(d)} = 1 for all d (by construction)" | the formula + Table 1 |
| 3.8 | "Reference: Dowker & Glaser, Class. Quantum Grav. 30 (2013) 195016, Table 1" | the journal reference |
| 3.9 | The Lean `def glaserCoefficient` below implements the stated formula | this repo |

### Evidence

- **3.1 HOLDS.** L. Glaser, *A closed form expression for the causal set d'Alembertian*, Class. Quantum Grav. **31** (2014) 095007 (arXiv:1311.1701). Title, author, year all correct.
- **3.8 HOLDS.** arXiv:1305.2588 = Dowker & Glaser, *Causal set d'Alembertians for various dimensions*, Class. Quantum Grav. **30** (2013) 195016. Its **Table 1** is captioned "Coefficients in the operator B^(d)" and tabulates `C1…C5` for `d = 1…7`.
- **3.5 HOLDS.** arXiv:2412.14036 = K. Yeats, *Combinatorial interpretation of the coefficients of the causal set d'Alembertian*. Its §1 reproduces Glaser's general form verbatim, including the even/odd split.
- **3.3 / 3.4 HOLD — exact match.** Yeats §1 (extracted from the PDF via `pdftotext`) gives

  ```
              Σ_{k=0}^{i-1} binom(i-1,k) (-1)^k  Γ(d/2 (k+1) + 2)  / ( Γ(d/2 + 2) Γ(1 + dk/2) )   for even d
  C_i^{(d)} =
              Σ_{k=0}^{i-1} binom(i-1,k) (-1)^k  Γ(d/2 (k+1) + 3/2) / ( Γ((d+3)/2) Γ(1 + dk/2) )   for odd d
  ```

  which is the docstring's formula character-for-character modulo the bound-variable name (`k` vs `j`).
- **Independent numeric cross-check against Dowker–Glaser Table 1** (the docstring's own claimed confirmation, re-run here). Table 1 reads:

  | d | C1 | C2 | C3 | C4 | C5 |
  |---|----|----|----|----|----|
  | 1 | 1 | −1/2 | | | |
  | 2 | 1 | −2 | 1 | | |
  | 3 | 1 | −27/8 | 9/4 | | |
  | 4 | 1 | −9 | 16 | −8 | |
  | 5 | 1 | −215/16 | 225/8 | −125/8 | |
  | 6 | 1 | −34 | 141 | −189 | 81 |
  | 7 | 1 | −6307/128 | 14749/64 | −10633/32 | 2401/16 |

  Evaluating the docstring's formula: d=1,i=2 → 1 − Γ(2.5)/Γ(1.5) = 1 − 3/2 = **−1/2** ✓ · d=2 → 1, −2, 1, 0 ✓ · d=3,i=2 → 1 − Γ(4.5)/(Γ(3)Γ(2.5)) = 1 − 35/8 = **−27/8** ✓ · d=4 → 1, −9, 16, −8, 0 ✓ (the Benincasa–Dowker 4-D layer weights) · d=5,i=2 → 1 − Γ(6.5)/(Γ(4)Γ(3.5)) = 1 − 231/16 = **−215/16** ✓ · d=6,i=2 → 1 − Γ(8)/(Γ(5)Γ(4)) = 1 − 35 = **−34** ✓. Both branches reproduce the published table.
- **3.7 HOLDS.** `i = 1` leaves only the `j = 0` term: even `Γ(d/2+2)/(Γ(d/2+2)Γ(1)) = 1`; odd `Γ((d+3)/2)/(Γ((d+3)/2)Γ(1)) = 1`. Table 1's `C1` column is all 1s. ✓
- **3.6 HOLDS.** Yeats writes `B^(d)φ(x) = ℓ⁻²( α_d φ(x) + β_d Σ_{i=1}^{⌊d/2⌋+2} C_i^{(d)} Σ_{y∈L_i} φ(y) )` — the layer sum starts at `i = 1`, so there is no layer 0. The Lean def returns `0` at `i = 0`. ✓
- **3.2 HOLDS.** Table 1 tabulates `d = 1…7` and DG explicitly note "The case of one dimension is included for completeness"; Glaser 2014's stated contribution is closed forms "valid in all dimensions".
- **3.9 HOLDS.** `glaserCoefficient` (line 180) computes `if i = 0 then 0 else Σ_{j∈range i} (-1)^j · choose (i-1) j · (if d % 2 = 0 then Γ(hd(j+1)+2)/(Γ(hd+2)Γ(j·hd+1)) else Γ(hd(j+1)+3/2)/(Γ((d+3)/2)Γ(j·hd+1)))` with `hd = d/2` — the docstring's formula exactly.

### Verdict: **ACCURATE**

Every checkable claim holds, including the numeric one the docstring asserts on its own behalf ("confirmed against Dowker-Glaser Table 1") — re-derived here independently across `d = 1…6`.

---

## Site 4 — `PhysProof/Foundations/QuantumDarwinism/NonlocalRealism.lean:134` (`wheeler_bit_not_hidden_variable` docstring)

### Claims extracted

| # | Claim | Checkable against |
|---|-------|-------------------|
| 4.1 | "No LocalHiddenVariableModel reproduces the four singlet correlations at the CHSH angles" | `BellTheorem.lean` |
| 4.2 | "This is `bells_theorem` restated under the Wheeler reading"; "this theorem is a corollary alias of `bells_theorem`" | this file's proof term |
| 4.3 | The settings used are "the CHSH singlet settings" (i.e. genuinely CHSH-violating) | arithmetic on `quantumCorrelation_singlet` + `chsh_inequality` |
| 4.4 | "An earlier version took two `QuantumBitSource` binders that appeared in neither the hypothesis nor the conclusion … the dead binders were dropped" (audit 2026-06-11) | git history |
| 4.5 | "The type now states exactly what is proved: the Bell obstruction itself" | statement vs. `bells_theorem` |
| 4.6 | A statement connecting a `QuantumBitSource`'s `born_rule` to LHV correlations "awaits a formalized measurement-statistics map"; the reading "lives in this docstring, not in the type" | repo-wide `QuantumBitSource` usage |

### Evidence

- **4.2 HOLDS.** The proof term is literally `bells_theorem h` (line 164).
- **4.5 HOLDS.** `wheeler_bit_not_hidden_variable`'s hypothesis is *token-identical* to the `∃` inside `bells_theorem` (`BellTheorem.lean:367-372`); the theorem is the contrapositive packaging (`… → False` vs `¬ ∃ …`). Nothing extra is claimed by the type.
- **4.1 HOLDS.** `bells_theorem` is a genuine theorem, proved from `chsh_inequality model` + `quantum_violates_chsh` + `linarith`. `BellTheorem.lean` contains **zero** `sorry` tokens, and `NonlocalRealism.lean:267` carries `assert_no_sorry wheeler_bit_not_hidden_variable`. `LocalHiddenVariableModel` (BellTheorem.lean:131) is a real structure — probability measure, dichotomic measurable outcome functions with `|A a l| ≤ 1`, `|B b l| ≤ 1` — not a bare `Prop`, so the `¬∃` is not vacuous by uninhabitedness.
- **4.3 HOLDS.** `quantumCorrelation_singlet θa θb = -cos(θa - θb)`. `chsh_inequality` bounds `|E(0,0)+E(0,1)+E(1,0)-E(1,1)| ≤ 2`. At the four cited settings the singlet values are `-√2/2, -√2/2, -√2/2, +√2/2`, giving that combination `= -2√2`, `|·| = 2√2 > 2`. These are genuine CHSH-violating settings, so the hypothesis is genuinely refutable rather than trivially so.
- **4.4 HOLDS.** `git show 3d9d266c0:…/NonlocalRealism.lean` (2026-04-08) gives the pre-audit signature verbatim:
  ```
  theorem wheeler_bit_not_hidden_variable
      (qbs₁ qbs₂ : QuantumBitSource)
      (h : ∃ (model : LocalHiddenVariableModel), …) : False :=
    bells_theorem h
  ```
  Exactly two `QuantumBitSource` binders, used in neither hypothesis nor conclusion nor proof term. They are gone at HEAD. The removal landed in `df4022966` ("s648: execute the full source audit — 227 findings fixed across 18 surfaces"), author + commit timestamp `2026-06-12 08:20:06 -0600`; the docstring dates the *audit* 2026-06-11, one day before the commit. That is a plausible audit-run-then-commit gap, not a claim contradicted by a source, so it is not counted as a defect.
- **4.6 HOLDS.** Repo-wide, `QuantumBitSource` appears only in its own `structure` definition and in prose (module docstring lines 34/39/44/95, this docstring lines 144/150). **No theorem anywhere consumes it**, and no map from `born_rule` to a correlation function exists. The docstring's self-description is exact.

### Verdict: **ACCURATE**

---

## Site 5 — `PhysProof/Physics/QFT/Axioms/LCQFT.lean:388` (`haagKastler_is_lcqft_on_minkowski_unconditional` docstring)

### Claims extracted

| # | Claim | Checkable against |
|---|-------|-------------------|
| 5.1 | "`GlobHypSpacetime` (above) carries exactly `carrier : Type*`, `dim : ℕ`, and two opaque placeholder `Prop`s (`IsGloballyHyperbolicP`, `HasCauchySurfaceP`)" | LCQFT.lean:151 |
| 5.2 | "There is **no metric and no causal relation**, so 'spacelike separated' **cannot be expressed at this layer at all** — the clause is not missing from the type, **it has nowhere to live**" | LCQFT.lean itself |
| 5.3 | "(i) isotony — present as DATA only. The middle factor is a *map* … There is no law on it" | the Σ-type at LCQFT.lean:470-472 |
| 5.4 | "the `sorry` has survived 28 attempts" | `.sorry-db` attempt log |
| 5.5 | s606 classification "witness-shallow AND trivially inhabitable" | attempt log |
| 5.6 | "inhabited by the empty assignment (`subalg := fun _ => PEmpty`, both maps by `PEmpty.elim`) for **every** `A` and `M_Mink`" | the type |
| 5.7 | s799: "prop-2026-08-05-005 (approved) attached `HasCausalOrder` to `GlobHypSpacetime` as an optional mixin (`CausalOrderOn`, `CausalMixin.lean`), wired so that on the Minkowski-typed spacetime the causal order IS `MinkowskiPrecedes` by `rfl`" | CausalMixin.lean |
| 5.8 | "`haagKastler_is_lcqft_on_minkowski_causal` (same file) states AND proves the three s791 clauses" | CausalMixin.lean |
| 5.9 | "exactly ONE statement-blocker: `A.algebra` carries no multiplication" | LCQFT.lean |

### Evidence

- **5.1 HOLDS.** `structure GlobHypSpacetime` (LCQFT.lean:151-162) has exactly `carrier : Type*`, `dim : ℕ`, `isGloballyHyperbolic : IsGloballyHyperbolicP carrier dim`, `hasCauchySurface : HasCauchySurfaceP carrier dim`; both predicates are declared `opaque … : Prop` (lines 126, 136) with `axiom …placeholder` dischargers.
- **5.3 HOLDS.** The middle factor is `((O₁ O₂ : Set M_Mink.carrier) → O₁ ⊆ O₂ → (subalg O₁ → subalg O₂))` (line 471) — bare data, no functoriality law.
- **5.6 HOLDS.** The s649 attempt record documents the probe `⟨fun _ => PEmpty, fun _ _ _ h => h, fun _ e => e.elim⟩` typechecking against the live build (2026-06-12).
- **5.5 HOLDS.** Attempt record [3] (session 606) reads verbatim "is BOTH witness-shallow AND trivially inhabitable".
- **5.7 HOLDS.** `CausalMixin.lean:246` `class CausalOrderOn (M : GlobHypSpacetime)`; `:277` `instance : CausalOrderOn minkowskiGlobHyp`; `:283-285` `theorem minkowskiGlobHyp_causal_order_is_minkowskiPrecedes : (causallyPrecedes (α := minkowskiGlobHyp.carrier)) = MinkowskiPrecedes := rfl` — literally `rfl`, as claimed. `prop-2026-08-05-005` is named in the module's own front matter.
- **5.8 HOLDS.** `CausalMixin.lean:470-492` states all three clauses (isotony-as-law in three parts, locality at separation grade, covariance over `IsCausalSymmetry`) and proves them by a term; `:542` carries `assert_no_sorry PhysProof.LCQFT.haagKastler_is_lcqft_on_minkowski_causal`, and every supporting lemma has its own `assert_no_sorry`.
- **5.9 HOLDS.** `LocCovQFTTheory.einsteinCausality` (LCQFT.lean:324-332) has the placeholder body `push f₁ _a₁ = push f₁ _a₁` with the in-file TODO "requires algebra M to be a (non)commutative algebra, not just a type." No `Mul`/algebra structure on `A.algebra` anywhere.
- **5.4 STALE.** At s791 the record held 28 prior attempts (s791 is entry [29]); today `scripts/attempt-log.py` reports **33**. The sentence is explicitly s791-timestamped, so this is a stale number rather than a mis-citation; recorded, not decisive.

- **5.2 FALSE.** This is the decisive one. The same file, 118 lines *above* this docstring, defines

  ```lean
  def SpacelikeSeparated (_M₁ _M₂ _N : GlobHypSpacetime)
      (f₁ : LocMorphism _M₁ _N) (f₂ : LocMorphism _M₂ _N) : Prop :=
    Disjoint (Set.range f₁.map) (Set.range f₂.map)
  ```

  and its own docstring (LCQFT.lean:255-261) says the opposite of site 5's claim, in as many words:

  > "disjointness is a *necessary* condition for spacelike separation … and **is expressible without a metric**. It is not vacuous — many morphism pairs fail it … This gives `einsteinCausality` a **non-trivial hypothesis even before the Lorentzian metric layer is added**."

  The file footer (LCQFT.lean:626-629) reinforces it: "Both SpacelikeSeparated (session 203) and IsCauchyMorphism (session 204) have been given real, non-vacuous, necessary-condition bodies." And `SpacelikeSeparated` is *consumed at this layer*: `LocCovQFTTheory.einsteinCausality` (line 326) quantifies over `SpacelikeSeparated M₁ M₂ N f₁ f₂`, i.e. over the very `A : LocCovQFTTheory` that site 5's theorem binds.

  So "spacelike separated" is expressed at this layer, without a metric, with a non-vacuous body, in this file. The defensible claim — that the *faithful* causal-disjointness notion needs the metric/causal layer — is a different and weaker claim, and is the one LCQFT.lean:263-266 actually makes. As written ("cannot be expressed at this layer at all", "it has nowhere to live"), the bullet is false against its own file.

### Verdict: **DEFECTIVE**

Decisive false claim: **"'spacelike separated' cannot be expressed at this layer at all — the clause is not missing from the type, it has nowhere to live"** — contradicted by `def SpacelikeSeparated` at LCQFT.lean:270 (same file, 118 lines above), whose docstring explicitly asserts it "is expressible without a metric" and gives `einsteinCausality` "a non-trivial hypothesis even before the Lorentzian metric layer is added." Secondary staleness: "survived 28 attempts" is now 33.

Note: the block's *conclusion* — that the sorry must not be closed, and that the honest statement is blocked on a missing layer — is not what fails here; every other claim in the block checks out. The failure is a specific overstatement about what the file can express.

---

## Site 6 — `PhysProof/Validation/ParticlePhysics/AsymptoticFreedomTest.lean:183` (`alpha_s_tau` docstring)

All PDG PDFs below were fetched from `pdg.lbl.gov` and read with `pdftotext`; quotes are verbatim.

### Claims and evidence

| # | Claim | Result |
|---|-------|--------|
| 6.1 | `α_s(m_τ²) = 0.314 ± 0.014` is the PDG **2024** value, Navas et al., PRD 110, 030001, **Sec. 9.4.1** | **HOLDS.** `rpp2024-rev-qcd.pdf` §9.4.1 ("Hadronic τ decays and low Q² continuum"), lines 2107-2108: *"This corresponds to αs(m²τ) = 0.314 ± 0.014."* Exact value, exact uncertainty, exact section. |
| 6.2 | "the τ sub-field input αs(m_Z²) = 0.1173 ± 0.0017" | **HOLDS.** Same review, line 2106: *"we arrive at αs(m²Z) = 0.1173 ± 0.0017, which we will use as the first input for determining the world average value of αs(m²Z)."* |
| 6.3 | "it is NOT the evolved-to-M_Z number" | **HOLDS.** The review presents 0.1173 as the τ-category input to the M_Z average and 0.314 as its m_τ-scale correspondent. |
| 6.4 | "The banked order targeted PDG 2022's 0.312 ± 0.015 (Workman et al., PTEP 2022 083C01)" | **HOLDS.** `rpp2022-rev-qcd.pdf` line 2260: *"αs(M²τ) = 0.312 ± 0.015."* PDG 2022 first author is R.L. Workman (running footer of that PDF). |
| 6.5 | "through s725 this Measurement carried 0.330(14), the **PDG 2014** τ pre-average (Olive et al., Chin. Phys. C 38, 090001)" | **HOLDS on both halves.** `rpp2014-rev-qcd.pdf` line 1815: *"αs(M²τ) = 0.330 ± 0.014, unchanged from its value in the 2012 review"*; the review's footer reads *"K.A. Olive et al. (PDG), Chin. Phys. C38, 090001 (2014)"*. Git: `git show 0c32b022e^:…AsymptoticFreedomTest.lean` gives `value := 330/1000`, `source := "PDG 2014, Olive et al. (Chin. Phys. C 38, 090001)…"`. |
| 6.6 | "the value matched neither its then-label 'PDG 2024' nor its PTEP-2022 DOI" | **HOLDS.** 0.330 ≠ 0.314 (2024) and ≠ 0.312 (2022). |
| 6.7 | "matching this file's `alpha_s_mz` citation and `@dashboard` URL" | **HOLDS.** `alpha_s_mz` (line 216) cites "PDG 2024, Navas et al., Phys. Rev. D 110, 030001"; the file's `@dashboard` block carries `url: https://pdg.lbl.gov/2024/reviews/rpp2024-rev-qcd.pdf`. |
| 6.8 | The Lean literals `314/1000`, `14/1000` | **HOLD** — `value := 314/1000`, `uncertainty := 14/1000`, `source`/`doi`/`year` all the 2024 edition. |

Not independently re-run: "All dependent running/ordering/disjointness theorems below re-proved at the new literal (margins ≥ 0.18)" — a build-state claim, not a source claim; no `lake build` was run (read-only audit). Nothing about it is contradicted.

### Verdict: **ACCURATE**

This block names four different PDG editions and gets all four right, including the two it explicitly rejects.

---

## Site 7 — `PhysProof/Validation/ParticlePhysics/GUTTest.lean:152` (`weak_mixing_angle_pdg` docstring)

### Claims and evidence

| # | Claim | Result |
|---|-------|--------|
| 7.1 | "The literals 0.23121 ± 0.00004 are the PDG **2020** global-fit ŝ_Z² — verified against the primary rpp2020-rev-standard-model.pdf ('the value 0.23121 ± 0.00004 from the global fit to all data')" | **HOLDS — the quoted string is verbatim.** `rpp2020-rev-standard-model.pdf` line 3184: *"the value 0.23121 ± 0.00004 from the global fit to all data."* Also line 2095 (`0.23121 ± 0.00004`) and line 3012 (`0.23121(4)`). |
| 7.2 | "PDG 2022 Workman gives 0.23122(4)" | **HOLDS.** `rpp2022-rev-standard-model.pdf` line 3085 `0.23122(4)`; line 3233 *"the value 0.23122 ± 0.00004 from the global fit to all data."* |
| 7.3 | "PDG 2024 Navas gives 0.23129(4)" | **HOLDS.** `rpp2024-rev-standard-model.pdf` line 3281 `0.23129(4)`; line 3395 *"the value 0.23129 ± 0.00004 from the global fit to all data."* (Distinct from the `0.23129 ± 0.00033` LHC `s̄²_ℓ` that appears in the 2020/2022 editions — the docstring's `(4)` is the right uncertainty.) |
| 7.4 | "the latter lives in `FundamentalConstantsTest.sin2_theta_w`" | **HOLDS.** `FundamentalConstantsTest.lean:244-252`: `value := 23129/100000`, `uncertainty := 4/100000`, source "S. Navas et al. (PDG), Phys. Rev. D 110, 030001 (2024)". |
| 7.5 | "Label, source, DOI, and year are harmonized to the edition the number actually comes from" | **HOLDS.** The def carries `source := "PDG 2020 MS-bar scheme"`, `doi := "10.1093/ptep/ptaa104"` (the PDG-2020 DOI), `year := 2020`. The prose correctly identifies `10.1093/ptep/ptac097` as the PDG-2022 DOI. |
| 7.6 | "the kernel-consumed value/uncertainty are untouched (consumers: `weakMixingAngleTest_consistent`, `weak_mixing_angle_matches_derived`, and WBosonTest's scheme-gap bracket over MS-bar 0.23121 vs on-shell 1−(m_W/m_Z)²)" | **HOLDS.** `GUTTest.lean:285` and `:306` declare both named theorems; `WBosonTest.lean:210-215` brackets `√(1 − 0.23121) ≈ 0.8768` against the measured ratio `0.88126` via `thetaW_scheme_gap_in_band`. |
| 7.7 | "Reference: PDG 2020, Zyla et al., PTEP 2020, 083C01 (MS-bar global fit)" | **HOLDS.** PDG 2020 = P.A. Zyla et al., PTEP 2020, 083C01; DOI `10.1093/ptep/ptaa104`. |

### Verdict: **ACCURATE**

Three editions named, three editions correct, including the deliberate choice to keep a 2020-edition literal under a 2020 label rather than silently upgrading it.

---

## Site 8 — `PhysProof/Validation/ParticlePhysics/HiggsTest.lean:359` (`fermiConstant_GeVm2` docstring)

The most claim-dense block in the batch: seven independent checkable assertions across four PDG editions plus CODATA.

### Claims and evidence

| # | Claim | Result |
|---|-------|--------|
| 8.1 | `G_F = 1.1663785(6)×10⁻⁵ GeV⁻²` is "the PDG 2025-update / PDG 2026 constants-table (**Table 1.1**) … evaluation" | **HOLDS.** `rpp2025-rev-phys-constants.pdf` and `rpp2026-rev-phys-constants.pdf` both print `GF/(ħc)³ = 1.166 378 5(6) ×10⁻⁵ GeV⁻²`. The PDG 2026 chapter is "1. Physical Constants" and its table is captioned *"Table 1.1: Revised May 2026 by D. Robinson (LBNL) and P.A. Zyla (LBNL)…"* — the table number is exactly as cited. |
| 8.2 | "…and EW-review (**eq. 10.24**) evaluation" | **HOLDS — verbatim.** `rpp2026-rev-standard-model.pdf`: *"The estimation of H3 reduces the uncertainty from missing higher orders significantly, resulting in / GF = 1.1663785(6) × 10⁻⁵ GeV⁻² , (10.24)"*. |
| 8.3 | "PDG table digit history: 2020 → …87 · 2022/2024 → …88 · 2025-revision/2026 → …85" | **HOLDS at every point.** 2020: `1.166 378 7(6)×10⁻⁵` · 2022: `1.166 378 8(6)×10⁻⁵` · 2024: `1.166 378 8(6)×10⁻⁵` · 2025: `1.166 378 5(6)` · 2026: `1.166 378 5(6)`. |
| 8.4 | "The 2025/2026 shift comes from the newly-estimated third-order QED term `H3 = −15.3 ± 2.3` in the muon-lifetime extraction (PDG 2026 EW review, eq. 10.24)" | **HOLDS.** Same review: *"coefficient H3 = −15.3 ± 2.3 has been estimated in Refs. [180–182]"* and, four lines later, the sentence that introduces eq. (10.24) attributes the reduced uncertainty to exactly that estimate. |
| 8.5 | "NIST CUU and the CODATA 2022 paper (**arXiv:2409.03787, eq. 218**) print `1.1663787(6)`" | **HOLDS — verbatim, right equation number.** arXiv:2409.03787 = Mohr, Newell, Taylor, Tiesinga, *CODATA Recommended Values … 2022*; its eq. **(218)** is `GF/(ħc)³ = 1.166 3787(6) × 10⁻⁵ GeV⁻² [5.1 × 10⁻⁷]`. The same value appears in its recommended-constants table. |
| 8.6 | "even while CODATA states its G_F is 'from the 2022 report of the PDG' (whose own table prints …88)" | **HOLDS — the quoted phrase is verbatim.** CODATA 2022 §10: *"The recommended values for the mass of the tau lepton mτ, Fermi coupling constant GF, and sine squared of the weak mixing angle sin²θW are from the 2022 report of the PDG."* And near eq. (217)-(219): *"values obtained from the most recent report of the PDG (Workman et al., 2022)"*. PDG 2022's own constants table prints …88. **The cross-body inconsistency the docstring records is real and reproducible.** |
| 8.7 | "it moves the derived `v = (√2 G_F)^(-1/2)` by ~2×10⁻⁵ GeV" | **HOLDS.** `δG/G = 2×10⁻⁷/1.1663785 = 1.71×10⁻⁷`; `δv/v = ½·δG/G`; `δv = 0.5 × 1.71×10⁻⁷ × 246.22 ≈ 2.1×10⁻⁵ GeV`. |
| 8.8 | The Lean literal | **HOLDS.** `11663785 / 1000000000000 = 1.1663785×10⁻⁵` — the PDG 2025/2026 digit. |
| 8.9 | "the central value is 246.22 GeV" (companion `higgsVev_derived_mem_band`) | **HOLDS.** `(√2 · 1.1663785×10⁻⁵)^(-1/2) = 246.218 GeV ∈ [246, 247]`. |

### Verdict: **ACCURATE**

Every numeric claim, every equation number, every table number, and both quoted phrases check out against the primary sources — including the claim about a *disagreement between two standards bodies*, which is the kind of assertion most likely to be a paraphrase and here is not.

---

## Site 9 — `PhysProof/Validation/ParticlePhysics/QCDTest.lean:147` (`strong_coupling_mz` docstring)

### Claims and evidence

| # | Claim | Result |
|---|-------|--------|
| 9.1 | "The literals 0.1180 ± 0.0009 are the PDG **2024** world average" | **HOLDS.** `rpp2024-rev-qcd.pdf` line 2678 `αs(mZ²) = 0.1180 ± 0.0009`; line 2694 *"αs(m²Z) = 0.1180 ± 0.0009. Compared to the previous edition, numerous points have been updated…"* |
| 9.2 | "PDG 2022 (Workman et al., PTEP 2022, 083C01) reports 0.1179 ± 0.0009" | **HOLDS.** `rpp2022-rev-qcd.pdf` line 2611 `αs(MZ²) = 0.1179 ± 0.0009`; line 2753 *"αs(MZ²) = 0.1179 ± 0.0009 ."* Footer: *"R.L. Workman et al. (Particle Data Group), Prog. Theor. Exp. Phys. 2022, 083C01 (2022)"* — matching the cited journal/volume. |
| 9.3 | "PDG 2024 (Navas et al., Phys. Rev. D 110, 030001) reports 0.1180 ± 0.0009" | **HOLDS** (same as 9.1). |
| 9.4 | "This def was previously half of a double chimera: here a 'PDG 2024' label sat over the PDG-2022 DOI (10.1093/ptep/ptac097) and author (Workman)" | **HOLDS.** `git show 653221351^:…/QCDTest.lean` gives verbatim `source := "PDG 2024, Workman et al. (PTEP 2022, 083C01)"`, `doi := "10.1093/ptep/ptac097"`, `year := 2024` — precisely the described chimera. |
| 9.5 | "Workman is the 2022 edition's first author; Navas is 2024's" | **HOLDS** (PDF footers of the respective reviews). |
| 9.6 | "The same-literal twin `alpha_s_mz` (AsymptoticFreedomTest) already carried the correct Navas citation" | **HOLDS.** `AsymptoticFreedomTest.lean:216-225`: same `1180/10000` ± `9/10000`, `source := "PDG 2024, Navas et al., Phys. Rev. D 110, 030001 (2024)"`, `doi := "10.1103/PhysRevD.110.030001"`. |
| 9.7 | "the kernel-consumed value/uncertainty are untouched" | **HOLDS** — pre- and post-correction values are both `1180/10000` and `9/10000`. |

### Verdict: **ACCURATE**

---

## Site 10 — `PhysProof/Validation/ParticlePhysics/TopQuarkTest.lean:183` (`top_mass_world` docstring)

### Claims and evidence

| # | Claim | Result |
|---|-------|--------|
| 10.1 | "The literals 172.57 ± 0.29 are the PDG **2024** average of published direct measurements (Navas et al., **Top Quark Listings, rpp2024**)" | **HOLDS — exactly, including the document.** `rpp2024-list-t-quark.pdf` line 32: *"OUR AVERAGE of 172.57 ± 0.29 GeV is an average of top mass measurements from…"*; line 43: *"172.57± 0.29 OUR AVERAGE Error includes scale factor of 1.5."* |
| 10.2 | "PDG 2022 (Workman et al., PTEP 2022, 083C01) gives 172.69 ± 0.30, which matches NEITHER literal" | **HOLDS.** `rpp2022-list-t-quark.pdf` line 32: *"OUR AVERAGE of 172.69 ± 0.30 GeV…"*; line 43 with scale factor 1.3. |
| 10.3 | "the label was right, the DOI was the prior edition's … DOI and author are harmonized" | **HOLDS.** The def carries `source := "PDG 2024, Navas et al., Phys. Rev. D 110, 030001"`, `doi := "10.1103/PhysRevD.110.030001"`, `year := 2024`. |
| 10.4 | "the kernel-consumed value/uncertainty are untouched (consumers: `top_yukawa_near_unity`, `topYukawaSq_derived_mem_band`, `topQuarkMassTest_consistent`, the long-chain bundle)" | **HOLDS as a naming claim** — all named consumers exist in the file. |
| 10.5 | **"Fine print: 172.57 ± 0.29 is the 2024 *Listings* average; the 2024 top-quark review's own headline average is 172.56 ± 0.31 — the file transcribes the former."** | **FALSE.** |

### Evidence for 10.5

`rpp2024-rev-top-quark.pdf` was fetched, converted, and searched exhaustively (including a whitespace/newline-stripped scan for `172.5X`, which is immune to pdftotext column breaks). The **complete** set of `172.NN` tokens in the 2024 top-quark review is:

```
172.08  172.13  172.25  172.34  172.35  172.44  172.52 (×2)
```

`172.56` does not occur anywhere in the 2024 top-quark review. What the review actually quotes in its mass subsection (§61.1.1.1) is the ATLAS+CMS **LHC combination**:

> "the combination of direct measurements at the LHC that yields 172.52 ± 0.14(stat.) ± 0.30(syst.) GeV [1]"

`172.56 ± 0.31` is the **PDG 2025 Listings** `OUR AVERAGE`, not any 2024 review number. Fetched `rpp2025-list-t-quark.pdf`:

> "OUR AVERAGE of 172.56 ± 0.31 GeV" · "172.56± 0.31 OUR AVERAGE" (scale factor 1.6)

The same whitespace-stripped scan over the **2025** and **2026** top-quark *reviews* likewise finds only `172.52` — so `172.56 ± 0.31` never appears in *any* top-quark review, in any edition. The docstring has cross-wired a **PDG 2025 Listings** value onto the **PDG 2024 review**, and presents it as an edition-internal Listings-vs-review discrepancy that does not exist.

(For completeness: `rpp2026-list-t-quark.pdf` now gives `OUR AVERAGE of 172.60 ± 0.27 GeV`. The def's own `172.57 ± 0.29` remains correct for the PDG 2024 edition it is labelled to, so the *measurement* is sound; the defect is confined to the provenance prose.)

### Verdict: **DEFECTIVE**

Decisive false claim: **"the 2024 top-quark review's own headline average is 172.56 ± 0.31"** — that number is the PDG **2025 Listings** average; the PDG 2024 top-quark review contains no such value (its only quoted mass figure is the LHC combination 172.52 ± 0.14 ± 0.30), and no PDG top-quark review of any edition quotes 172.56 ± 0.31.

---

## Notes on method and limits

- Every PDG claim in sites 6-10 was checked against **the specific named edition's primary PDF** on `pdg.lbl.gov` (2014/2020/2022/2024/2025/2026 as required), read via `pdftotext`. No edition substitution was made anywhere; no site needed an `UNCHECKABLE` grade on source-access grounds.
- The one claim reachable only through an authenticated API — Lean4Lean commit `9e068dc` dated 2026-04-13 (site 1) — could not be verified (GitHub returned 401 for both `gh` and unauthenticated fetch) and was **not** counted against site 1; site 1's defect rests on independently verified facts (`lean-toolchain` and the master commit feed).
- No repo file outside this report was modified, and nothing was committed.
