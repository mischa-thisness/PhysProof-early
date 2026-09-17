# prop-2026-09-09-002 — option (a) diff plan: re-domain `freeScalarField` to the finite-particle submodule

Session 904 (2026-09-17). Decision-prep for Mischa. Every line number below was
re-measured at worktree HEAD `7659e3c22` (= main `3daefe2c5` + the s904 smul
retirement). Nothing here is a recommendation beyond the proposal's own (a)/(b);
it is the exact cost and shape of (a).

## 0. State after s904 (what this plan starts from)

| Item | Before s904 | Now (7659e3c22) | Under (a) |
|---|---|---|---|
| `private axiom` count in `ScalarField.lean` | 16 | **15** (smul retired to a theorem, same name, `:1030`) | 15 (`map_add` out, `poincareRep_domain` in) |
| Named axioms in `#print axioms freeScalarField_isWightman` | 17 (16 SF + `bosonGramPerm_cons_laplace`) | **16** (build log, `ScalarField.lean:1514`) | 16 |
| `freeScalarField_fieldMap_map_smul_axiom` | axiom, docstring "same blocker as map_add" | theorem; closure `[propext, Classical.choice, Quot.sound, bosonGramPerm_cons_laplace]`, no `sorryAx` | unchanged; its finite-particle restriction is a one-line corollary |
| `freeScalarField_fieldMap_map_add_axiom` (`:898-904`) | axiom, FALSE on `⊤` | axiom, FALSE on `⊤` (kernel-refuted, S8 probes) | deleted, replaced by a **theorem** on the finite-particle domain |

The smul retirement is the proposal's "free win" and is already landed; it does
not depend on (a)/(b). The mechanism it exposed is the whole reason (a) works:
the `dite (Memℓp …)` guard inside `BoseFockSpace.creation`/`annihilation`
(`FockSpace.lean:4478-4514`) is *homogeneous* (a nonzero scalar never moves a
component family into or out of ℓ²) but not *additive*. On finite-particle
states the guard is always true, so both linearity properties collapse to the
CLM linearity of `creationH`/`annihilationH`.

## (i) Does a finite-particle submodule of `BoseFockSpace` already exist?

**No.** Measured in `PhysProof/Physics/QFT/FreeField/FockSpace.lean`:

- No `Submodule ℂ (BoseFockSpace h)` is declared anywhere (`grep -n Submodule`
  hits only exterior-power spans at `:1848-2320` and `:5340-5389`, none on the
  Fock space).
- No `Finsupp`/`finite-support` definition on the Fock space; `Finsupp` hits
  (`:2095-2274`) are all inside the fermionic Gram-determinant proofs.
- The finite-particle predicate exists only as an **inline hypothesis** on two
  public theorems and two private lemmas:
  - `ccr` `:5210-5213`: `(hΨ : ∃ N, ∀ n, N ≤ n → Ψ.1 n = 0)`.
  - `creation_adjoint` `:4734-4739`: takes the two `Memℓp` witnesses directly
    (`hΦ : Memℓp (fun n => match n with | 0 => 0 | k+1 => creationH h f k (Φ.1 k)) 2`,
    `hΨ : Memℓp (fun n => annihilationH h f n (Ψ.1 (n+1))) 2`).
  - `private lemma creation_memℓp_of_finite` `:5136-5153` and
    `private lemma annihilation_memℓp_of_finite` `:5157-5167` — exactly the two
    OVD-shaped `Memℓp` obligations, already proved, but `private`.
- Mathlib supplies no density lemma for finitely-supported sequences in `lp`
  as such; the tool is `lp.hasSum_single`
  (`.lake/packages/mathlib/Mathlib/Analysis/Normed/Lp/lpSpace.lean:1150`,
  `[Fact (1 ≤ p)] (hp : p ≠ ⊤) (f : lp E p) : HasSum (fun i => lp.single p i (f i)) f`),
  whose finite partial sums are finite-particle states.

### Definition to add (FockSpace.lean, `namespace BoseFockSpace`, after `annihilation_component_eq` `:4652`)

```lean
/-- The finite-particle states: `Ψₙ = 0` for all large `n`. This is the
    natural (dense, invariant) domain of `creation`/`annihilation`, on which
    the `dite (Memℓp …)` guard in both operators is always satisfied. -/
def finiteParticle : Submodule ℂ (BoseFockSpace h) where
  carrier := {Ψ | ∃ N, ∀ n, N ≤ n → Ψ.1 n = 0}
  zero_mem' := ⟨0, fun _ _ => rfl⟩
  add_mem' := fun ⟨N₁, h₁⟩ ⟨N₂, h₂⟩ =>
    ⟨max N₁ N₂, fun n hn => by
      change _ + _ = 0            -- `(Ψ + Φ).1 n` is `Ψ.1 n + Φ.1 n` definitionally
      rw [h₁ n (le_of_max_le_left hn), h₂ n (le_of_max_le_right hn), add_zero]⟩
  smul_mem' := fun c _ ⟨N, hN⟩ =>
    ⟨N, fun n hn => by change c • _ = 0; rw [hN n hn, smul_zero]⟩
```

(The `change c • _ = 0` step is the pattern already used by the S8 probe's
`FP_smul`, `META/batch1-soundness-2026-09-08/probes/S8-fieldmap-4.lean:68-72`;
`(c • Ψ).1 n ≡ c • Ψ.1 n` and `(Ψ + Φ).1 n ≡ Ψ.1 n + Φ.1 n` are definitional
for `lp`, as the s904 `creation_smul_full` proof also relies on.)

### Existing lemmas that discharge each OVD-shaped obligation on it

| Obligation | Discharged by | Where / status |
|---|---|---|
| `vacuum ∈ finiteParticle` | `lp.single_apply_ne` (vacuum is `lp.single 2 0 v₀`) | pattern at `FockSpace.lean:4530-4532` (`vacuum_annihilation`) and probe `S8-fieldmap-4.lean:92-96` (`FP_y 0`) — new 3-line lemma |
| `creation g` preserves it | `creation_sector0` `:4547` + `creation_memℓp_of_finite` `:5136` (make public) + `map_zero` | probe `FP_creation` `S8-fieldmap-4.lean:59-66` — bound `N+1` |
| `annihilation f` preserves it | `annihilation_memℓp_of_finite` `:5157` (make public) + `map_zero` | same shape, bound `N` (s653 `ccr` assembly uses exactly this at `:5231-5234`) |
| `creation_adjoint`'s two `Memℓp` hypotheses on it | `creation_memℓp_of_finite` / `annihilation_memℓp_of_finite` | already how `ccr` `:5219/:5232` feeds them |
| `creation g (Ψ + Φ) = creation g Ψ + creation g Φ` on it | good branch on all three (the two `_of_finite` lemmas), then `Subtype.ext` + `map_add` of `creationH` | new, ~15 lines, mirrors `creation_smul_full` `ScalarField.lean:925-964` with `dif_pos` instead of the branch split |
| same for `annihilation` | idem | ~12 lines |
| smul on it | **already a full-domain theorem** (`creation_smul_full` `:925`, `annihilation_smul_full` `:966`, s904) | zero new lines |
| density | `lp.hasSum_single` + `Submodule.mem_span`-free argument: partial sums `∑_{i<N} lp.single 2 i (Ψ.1 i)` lie in `finiteParticle` and converge to `Ψ` | new, ~25 lines (`HasSum.tendsto_sum_nat` + `Dense` via `mem_closure_of_tendsto`) |

## (ii) Every site in `ScalarField.lean` that relies on `commonDomain = ⊤`

`grep -n "mem_top\|⊤"` at HEAD (the `ContDiff ℝ ⊤` hits at `:279/:445/:446/:467/:1177` are smoothness orders, not the domain, and are untouched):

| Line(s) | Current text | Replacement obligation under (a) |
|---|---|---|
| `:900-904` | `map_add_axiom` binders `x y : (⊤ : Submodule ℂ …)`, wrappers `⟨segalFieldFn …, Submodule.mem_top⟩` | **delete the axiom**; new `private theorem segalFieldFn_map_add_fp` on `scalarFPDomain` with wrappers `⟨…, segalFieldFn_mem_fp …⟩`; proof = `Subtype.ext` + creation/annihilation additivity on the domain (from (i)) |
| `:1032-1035` | smul theorem binders on `⊤` (s904) | keep as is (it is true and proved on `⊤`); add the 1-line corollary `segalFieldFn_map_smul_fp` on the narrowed domain by `Subtype.ext (segalFieldFn_smul …)` — the wrappers change, the content does not |
| `:1056-1064` | `covariance_axiom`: `x : (⊤ : …)`, inner `⟨segalFieldFn …, Submodule.mem_top⟩`, and the poincareRep image is fed back as a bare vector | restate with `x : scalarFPDomain m hm`, inner wrapper `⟨…, segalFieldFn_mem_fp …⟩`, and the transformed vector wrapped with the **new** `poincareRep_domain` axiom (see (iii)). Exact text drafted in `META/batch1-soundness-2026-09-08/findings/S8-fieldmap.progress.md:96-98` |
| `:1116-1125` | `locality_axiom`: `x : (⊤ : …)` and three `Submodule.mem_top` wrappers | restate on `scalarFPDomain` as a bare-vector equality `segalFieldFn f (segalFieldFn g x.val) = segalFieldFn g (segalFieldFn f x.val)`; field satisfied by `Subtype.ext ∘ axiom`. Exact text at `S8-fieldmap.progress.md:83-93` |
| `:1139` | `commonDomain := ⊤` | `commonDomain := scalarFPDomain m hm` where `scalarFPDomain m hm := BoseFockSpace.finiteParticle (OneParticleSpace m hm)` (a `def` so the `ScalarFockSpace`/`BoseFockSpace` instance-path mismatch found in s904 — `rw` fails across the two `SMul` paths, `exact` at default transparency works — is confined to one place) |
| `:1140` | `domain_dense := by rw [Submodule.top_coe]; exact dense_univ` | `domain_dense := BoseFockSpace.finiteParticle_dense _` (from (i)) |
| `:1142` | `vacuum_in_domain := Submodule.mem_top` | `:= BoseFockSpace.vacuum_mem_finiteParticle _` |
| `:1156-1159` | `fieldMap` `toFun := fun ⟨Ψ, _⟩ => ⟨segalFieldFn m hm f Ψ, Submodule.mem_top⟩`, `map_add' := map_add_axiom`, `map_smul' := map_smul_axiom` | `toFun := fun ⟨Ψ, hΨ⟩ => ⟨segalFieldFn m hm f Ψ, segalFieldFn_mem_fp m hm f hΨ⟩`, `map_add' := segalFieldFn_map_add_fp m hm f`, `map_smul' := segalFieldFn_map_smul_fp m hm f` — **both theorems** |
| `:1163-1164` | `poincareRep_domain := fun _ _ => Submodule.mem_top` + comment "commonDomain = ⊤, so invariance under U(g) is immediate (s799)" | `:= freeScalarField_poincareRep_domain_axiom m hm` — the ONE new axiom, see (iii) |
| `:1135` | `@[nolint sorryInDef]` on the def | remove (the def has carried no `sorry` since s239; S8 progress `:117`) |
| `:1285-1288` | `freeScalarField_isWightman` `change` block: `⟨…vacuum, …vacuum_in_domain⟩` and `(freeScalarField m hm).commonDomain.smul_mem c …` | unchanged text — it is written against the structure's own fields, not against `⊤`; the `Subtype.ext_iff.mp hc` extraction at `:1293` still yields the bare-vector equation. Re-check only that `change` still elaborates with the non-`⊤` carrier (it should: nothing in it unfolds `commonDomain`) |
| `:1513-1517` | three `@audit type:axiom-trace … sorryAx` markers | already wrong (no `sorryAx`; 16 named axioms) — correct in the same pass |
| `:1520-1556` | guard block, incl. the s904 `assert_no_sorry freeScalarField_fieldMap_map_smul_axiom` | add `assert_no_sorry segalFieldFn_map_add_fp`; guards on `_massGap/_isWightman/_twoPoint` stay green (no sorry introduced) |

Two further in-file consumers use the field map only through the structure and
need no edit: `freeScalarField_massGap` `:1346` and `freeScalarField_twoPoint`
`:1401` (their closures lose `map_add_axiom` and gain `poincareRep_domain_axiom`).

## (iii) The `poincareRep_domain` obligation (`:1163`)

`WightmanTheory.poincareRep_domain` (`Axioms/WightmanAxioms.lean:676-677`) is
`∀ (g : PoincareCover) (x : commonDomain), poincareRep g (x : H) ∈ commonDomain`.
With `commonDomain = ⊤` it is `Submodule.mem_top`. With
`commonDomain = scalarFPDomain` it asks: **the finite-particle submodule is
invariant under every `freeScalarField_poincareRep_axiom m hm g`**.

Why it becomes exactly one new honest axiom: `poincareRep` is itself the
opaque axiom `freeScalarField_poincareRep_axiom` (`:796-797`,
`PoincareCover → (ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)`) with no
construction behind it — there is no data from which to *prove* that it maps
finite-particle states to finite-particle states. The true statement (Γ(U)
acts sector-wise, `Γ(U)|_{n} = U^{⊗n}`, so it preserves every sector and hence
finite support) is a property of second quantization the tree does not yet
have. Text (S8 progress `:78-81`):

```lean
private axiom freeScalarField_poincareRep_domain_axiom (m : ℝ) (hm : 0 < m) :
    ∀ (g : PoincareCover) (x : ScalarFockSpace m hm),
      x ∈ scalarFPDomain m hm →
        freeScalarField_poincareRep_axiom m hm g x ∈ scalarFPDomain m hm
```

It is TRUE (sector-preservation of Γ(U)), unlike the two it replaces.

Retirement: the same plan that retires `poincareRep_axiom` itself —
`PhysProof/Physics/QFT/FreeField/SecondQuantization.lean` (charter Layer 8;
named as the retirement plan for the `poincareRep` group at
`Axioms/MathLibDebt.lean:~793-796` and for `translations_generated_axiom` at
`ScalarField.lean:1066-1094`, retirement plan at `:1082`). Once `poincareRep g := Γ(U₁(g))` is built
sector-wise, sector-preservation is `rfl`-grade and the axiom discharges to a
theorem in the same commit; it cannot outlive `poincareRep_axiom`.

Net axiom accounting for (a), from the post-s904 state: `map_add` out (−1,
FALSE), `poincareRep_domain` in (+1, TRUE) → 15 private axioms in
`ScalarField.lean`, all now believed true; `isWightman` closure stays at 16
named axioms.

## (iv) Downstream consumers of `freeScalarField` outside the file

`grep -rn freeScalarField PhysProof --include='*.lean' | grep -v FreeField/ScalarField.lean`:

| Consumer | Uses | Changes under (a)? |
|---|---|---|
| `Physics/QFT/Axioms/Reconstruction.lean:1560-1561` — `OS_reconstruction_unconditional` witnesses `⟨ScalarFockSpace 1 one_pos, freeScalarField 1 one_pos, freeScalarField_isWightman 1 one_pos⟩` | the structure + `isNontrivial` only | **No source change.** Closure changes (−`map_add_axiom`, +`poincareRep_domain_axiom`) |
| `Targets/YangMillsMassGap.lean:786-795` — `free_scalar_has_mass_gap` = `freeScalarField_massGap` with the two `spectralMeasureH` hypotheses | `.spectralMeasureH`, `.hasMassGap` | **No source change.** Closure changes as above; the `@audit type:axiom-trace … sorryAx` marker at `:861-862` is wrong today (no `sorryAx`) and should be corrected in the pass |
| `Physics/Quantum/SchrodingerEquation.lean:454-455` — `hydrogen_hamiltonian_selfadjoint_unconditional` uses `(freeScalarField 1 one_pos).energyMomentumOp 0` and `.momentum_selfAdjoint 0` | two Poincaré-sector fields | **No source change**; its `assert_no_sorry` (S8 finding S8-05) stays green |
| `Axioms/MathLibDebt.lean:863-882` — ledger strings `"freeScalarField_fieldMap_map_add_axiom"`, `"freeScalarField_fieldMap_map_smul_axiom"` + the retirement-plan comment "the ⊤-domain statement then follows for the honest domain" | string registry | delete the `map_add` entry; keep or re-annotate the `smul` string (it now names a theorem — the s904 docstring says why the name was kept); rewrite the clause — the ⊤-domain additivity statement does NOT follow, it is false; add a `poincareRep_domain_axiom` entry with the SecondQuantization retirement plan |
| `Util/AxiomCooccurrence.lean:204, 365-367` | prose counts | see (v) |
| `Util/AxiomCarriers.lean:289, 451` | prose "every `freeScalarField_*` axiom" | still true after (a); no edit needed |

Kernel-level blast radius (proposal): 9 carriers, all through
`freeScalarField`; none references the fieldMap axioms by name, so (a) is
source-invisible to all of them.

## (v) Public prose asserting the false claim — re-verified at HEAD

1. `Papers/modules/PhysProof_Physics_QFT_FreeField_ScalarField.html:175` — **exists, quoted verbatim:**
   > "In the current state these two properties are supplied as the named axioms `freeScalarField_fieldMap_map_add_axiom` and `freeScalarField_fieldMap_map_smul_axiom`: they are true on the natural finite-particle-state domain, but the Lean proof on the *full* Fock space is blocked by the `dite(Memℓp)` case-branching inside the Mathlib-style creation and annihilation operators. […] its concrete fields (`vacuum`, `fieldMap`, `commonDomain = ⊤`, density of the domain, vacuum membership and unit norm) are honest"

   False in two ways today: `map_add` on the full space is refuted (not "blocked"), and after s904 `map_smul` is not an axiom at all. Under (a) the sentence becomes true by construction (domain = finite-particle, both linearity properties theorems) and `commonDomain = ⊤` must be rewritten.

2. `Papers/yang-mills/index.html:814` — **exists, quoted:**
   > "`OS_reconstruction_unconditional` (abstract; `Reconstruction.lean:1535`). Witnesses inhabitation of `∃ qft : WightmanTheory Unit H, qft.isNontrivial`; proved by the free scalar field at unit mass (`freeScalarField 1 one_pos`). Structurally: 'some' nontrivial Wightman theory exists, independent of the OS input."

   Does not state the linearity claim itself; it presents `freeScalarField 1 one_pos` as a proof of inhabitation while that witness currently carries a kernel-false axiom (warrant-empty, per the proposal). Under (a) it becomes an honest (axiom-carrying, all-true) witness; the sentence needs only a closure note.

3. `Papers/yang-mills/drafts/06-capstones.tex:467-472` — **exists** (the proposal's `drafts/06-capstones.tex:470`; there is also `Papers/gup/drafts/06-capstones.tex`, not this text); LaTeX source of item 2, same wording ("proved by the free scalar field at unit mass (\Lean{freeScalarField 1 one\_pos})"). Same treatment.

4. `Papers/modules/PhysProof_Targets_YangMillsMassGap.html:170` — **exists, quoted:**
   > "The proof delegates to `freeScalarField_massGap`, propagating the two spectral-measure hypotheses. The two hypotheses are the rigorous content of 'no spectrum strictly between $0$ and $m$, but spectrum at and above $m$' — the cleanest possible instance of a mass gap, and the template the gauge theories aspire to."

   Presents `free_scalar_has_mass_gap` as a clean instance; it inherits the false axiom today. Under (a) the delegation is unchanged and the sentence becomes accurate once a closure note is added.

5. `PhysProof/Util/AxiomCooccurrence.lean:365-367` — **exists, quoted:**
   > "Heaviest carriers are the free-scalar-field cluster (`freeScalarField`, `freeScalarField_isWightman`, `free_scalar_has_mass_gap`, `OS_reconstruction_unconditional`, `hydrogen_hamiltonian_selfadjoint_unconditional`) at 17 declared axioms each"

   Already stale after s904: the live count is **16** (build log at `ScalarField.lean:1514`). Under (a) it stays 16. Rewrite to 16 in the same pass (or to an AUTO-STATE marker, per OPERATIONS.md's live-count rule).

6. (Not in the proposal's list, found by the S8 progress file and re-verified:) `PhysProof/Targets/YangMillsMassGap.lean:861-862` and `ScalarField.lean:1513-1517` — `@audit type:axiom-trace axioms:propext,Quot.sound,Classical.choice,sorryAx` markers on `free_scalar_has_mass_gap`, `freeScalarField_isWightman/_massGap/_twoPoint`. All four are wrong today (no `sorryAx`, 16 named axioms) independent of (a)/(b).

## (vi) LOC estimate and landing order

| Step | File | New/changed LOC | Depends on |
|---|---|---|---|
| 1 | `FockSpace.lean`: `finiteParticle` submodule + `vacuum_mem` + `creation_mem` + `annihilation_mem` + `finiteParticle_dense`; drop `private` on the two `_memℓp_of_finite` lemmas (`:5136`, `:5157`) | ~90 | — |
| 2 | `FockSpace.lean`: `creation_add_of_mem` / `annihilation_add_of_mem` (additivity on the domain) | ~35 | 1 |
| 3 | `ScalarField.lean`: `scalarFPDomain`, `segalFieldFn_mem_fp`, `segalFieldFn_map_add_fp`, `segalFieldFn_map_smul_fp` (corollary of s904 `segalFieldFn_smul`) | ~45 | 1, 2 |
| 4 | `ScalarField.lean`: delete `map_add_axiom` (`:897-904`); add `poincareRep_domain_axiom` after `:811`; restate `covariance_axiom` (`:1054-1064`) and `locality_axiom` (`:1110-1125`); rewire the six structure fields (`:1139/:1140/:1142/:1156-1159/:1163`); drop `@[nolint sorryInDef]` (`:1135`); fix the three `@audit` lines (`:1513-1517`); extend the guard block | ~60 changed | 3 |
| 5 | Build `ScalarField` (4 s incremental, measured s904), then `Reconstruction`, `YangMillsMassGap`, `SchrodingerEquation`, `MathLibDebt`, `AxiomCooccurrence` — all `#print axioms` closures move −1/+1 | 0 | 4 |
| 6 | `Axioms/MathLibDebt.lean:863-882` ledger; `Util/AxiomCooccurrence.lean:365-367` count; `Targets/YangMillsMassGap.lean:861-862` marker | ~20 | 5 |
| 7 | Prose: `Papers/modules/…ScalarField.html:175`, `Papers/yang-mills/index.html:814`, `Papers/yang-mills/drafts/06-capstones.tex:467-472`, `Papers/modules/…YangMillsMassGap.html:170`; `.refuted-axioms.json` (register `map_add` as refuted-then-retired; the refutation theorem lives only in `META/batch1-soundness-2026-09-08/probes/S8-fieldmap-2..5.lean` today and is not in-tree) | ~15 prose lines + JSON | 4 |

Total: **~230 Lean LOC** (S8 progress's earlier estimate was ~140 + ~250 =
~390; the s904 smul work removed the full-domain smul lemmas and the escaper
construction is not needed for (a) itself) plus ~35 lines of ledger/prose.
Steps 1-3 are independent of the decision and are honest strengthenings on
their own (a dense invariant domain with proved linearity is useful regardless);
only step 4 onward is the (a)/(b) fork.

Option (b) for reference (not recommended over (a) here; both are Mischa's):
delete `map_add_axiom` and accept a `sorry` on `map_add'` on `⊤`. The S8
progress file (`:66-71`) records why this is not available as stated: a `sorry`
on a kernel-false Prop is forbidden by CLAUDE.md Core Principle 5, so (b) would
in fact have to be a `def freeScalarField … := sorry`-grade inhabitation hole,
which breaks the three `assert_no_sorry` guards at `ScalarField.lean:1547-1549`
and the one in `SchrodingerEquation.lean`.
