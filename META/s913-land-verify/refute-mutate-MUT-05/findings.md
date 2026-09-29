# refute-mutate-MUT-05 — findings (appended as established)

## RM05-01 [info] REPRODUCED (file-level, independent re-read): the m06b evidence is faithful.
- `diff mutate_00_base.lean m06b_repBW_no_dom.lean` is a single edit at L115-117: the domain clause
  `(∀ x, x ∈ D(T) ↔ Integrable λ² μ_x) ∧` is removed from the iff's RHS; nothing else changes.
- `m06b_repBW_no_dom.out`: first error L120:10 "Invalid ⟨...⟩ notation ... is not an inductive type",
  second L121:11 "rcases failed ... not an inductive datatype"; sorryAx confined to
  `representsBW_iff_dom_tie_m`, all 12 other `_m` twins pure kernel. rc=1. Matches the mutate lens report.
- Location check: `theorem representsBW_iff_dom_tie` is at BorelGradeUnbounded.lean:928 (grep -n). Exact.
- Verdict on this part: the kill is a ROUTE kill (the proof destructures a conjunction that no longer exists),
  exactly as the finding says. Not overstated.

## RM05-02 [info] REASONED: the finding's dimension-1 argument is correct.
- `UnboundedOperator` has `domain_dense : Dense (domain : Set H)` as a structure field (Basic.lean:174), so on
  H = ℂ every operator has domain ℂ and is `c • id`; `IsSelfAdjoint` (Adjoint.lean:330) then forces c real.
- A Borel PVM on ℂ takes values in {0, id}, so S ↦ [E S = id] is a {0,1}-valued σ-additive Borel measure on ℝ,
  hence a Dirac mass δ_θ (ℝ is standard Borel). Tie: c⟪x,y⟫ = θ⟪x,y⟫ ⇒ c = θ ⇒ T = ∫λ dδ_θ. So the mutant
  holds in dimension 1; the same argument (domain = H, everything bounded, tie on H×H) shows it holds in every
  finite dimension. No cheap kernel counter-model exists; the finding is right about that.
- The structural claim "a counter-model needs D(T) ⊄ D_E" is also right: if D(T) ⊆ D_E then the tie plus
  `inner_unbOpB`/`unbOpB_symmetric` (both slots in D_E) and density give T ⊆ ∫λdE, and a self-adjoint operator
  has no proper self-adjoint extension, so T = ∫λdE.

## RM05-03 [medium → against the FINDING, not the landing] REASONED: the mutant's truth value is NOT open — it is FALSE.
- Standard counter-model (Reed–Simon / Kato): H = L²(0,1). E = spectral measure of the NEUMANN Laplacian
  A = −d²/dx², D(A) = {u ∈ H² : u'(0)=u'(1)=0}; its form is q_A(u,v) = ∫ u'·conj(v') on Q(A) = H¹(0,1), and for
  u,v ∈ Q(A) one has ∫λ dμ^A_{u,v} = ⟪A^{1/2}u, A^{1/2}v⟫ = q_A(u,v). T = DIRICHLET Laplacian, D(T) = H² ∩ H¹₀,
  self-adjoint. For u,v ∈ D(T) ⊆ H¹: ⟪Tu,v⟫ = ∫ −u''·conj v = ∫ u'·conj v' (boundary term dies since v(0)=v(1)=0)
  = q_A(u,v) = ∫λ dμ^A_{u,v}. So the TIE holds on D(T)×D(T), yet T ≠ A: sin(πx) ∈ D(T) \ D(A).
  Hence `RepresentsBW T hsa E` is FALSE (its domain clause fails at sin πx) while the mutant's RHS is TRUE.
- Lean-convention check: `offDiagIntegralB` (BorelPVM.lean:704) is the 4-term polarization of Bochner integrals
  ∫λ dμ_{u±v}, ∫λ dμ_{u∓iv}; all four vectors lie in Q(A) (a subspace) where λ ∈ L¹(μ_w) (∫λ dμ_w = ‖A^{1/2}w‖² < ∞),
  so no "non-integrable ⇒ 0" junk enters: the Lean RHS equals the genuine form value. The counter-model transfers.
- Discrete variant (ℓ²(ℕ), same mechanism): A = diag(n), Q(A) = {x : Σ n|x_n|² < ∞}; the functional
  φ(x) = Σ n^{-1/2} x_n is form-continuous (Σ 1/n² < ∞) but not ℓ²-continuous (Σ 1/n = ∞), so Q' = ker φ ∩ Q(A)
  is form-closed and ℓ²-dense; the self-adjoint operator T of the closed form q_A|Q' (Kato) satisfies the tie on
  D(T)×D(T) and D(T) ∋ α(n^{-3/2})_n − (απ²/6)e₁ ∉ D(A).
- Consequence for the finding: (i) "truth value unsettled" is true of the mutate lens's own work but the question is
  settled by standard theory; (ii) the sentence "if TRUE, the domain clause ... is redundant and the theorem could be
  strengthened" has a false antecedent: the domain clause is LOAD-BEARING; (iii) branch (a) of the SUGGESTED FIX
  ("prove tie ⇒ T = ∫λ dE for self-adjoint T") asks for a proof of a false statement — a defect of the fix.
- Why not KERNEL-CHECKED: every counter-model is genuinely infinite-dimensional and needs an unbounded self-adjoint
  T NOT simultaneously diagonalisable with E (same-basis diagonal T's are pinned by the tie on basis vectors, and
  bounded T's by the tie on D(A)). The tree has no Sobolev spaces and no Kato representation theorem; building
  either is session-scale, not a 300 s probe. Recorded as REASONED.

## RM05-04 [low, corrected fix] KERNEL-CHECKED: the TRUE strengthening is the one-sided domain inclusion, not the clause drop.
- Probe `rm05_01_subset_tie.lean` (imports BorelGradeUnbounded), rc=0, no "declaration uses 'sorry'":
  `eq_unbOperatorB_of_subset_tie_RM05 (T) (hsa) (E) (hsub : ∀ x, x ∈ D(T) → Integrable λ² μ_x) (htie) : T = unbOperatorB E idℂ _`
  `representsBW_iff_subset_tie_RM05 : RepresentsBW T hsa E ↔ ((∀ x, x ∈ D(T) → Integrable λ² μ_x) ∧ tie)`
  `subset_tie_of_dom_tie_RM05` (sanity: landed RHS ⇒ new RHS, so the new ↔ has the same LHS and a weaker RHS).
  #print axioms, all three: [propext, Classical.choice, Quot.sound]. Evidence: rm05_01_subset_tie.out.
- Mechanism: the landed proof never uses `hsa`; the one-sided version uses it exactly once, for `D_E ⊆ D(T)`:
  for y ∈ D_E, `x ↦ ⟪y, T x⟫ = ⟪(∫λdE) y, x⟫` (via hval + unbOpB_symmetric) exhibits y ∈ adjointDomain T = domain T (hsa.1).
- Relation to MUT-05: the finding's proposed strengthening (drop the clause) is false (RM05-03); this is the
  correct, kernel-checked replacement for branch (a) of its SUGGESTED FIX. Optional for the landing.

## RM05-05 [info] KERNEL-CHECKED FALSITY CONTROL: `hsa` is load-bearing in the corrected fix (it cannot be pushed further).
- Probe `rm05_02_no_hsa_control.lean` (imports BorelGradeUnbounded), rc=0 on attempt 2 (attempt 1 failed only on
  `(0 : DiagH) k` needing `lp.coeFn_zero`), no "declaration uses 'sorry'":
  `subset_tie_no_hsa_FALSE_RM05 : ¬ (∀ T E, (D(T) ⊆ D_E) → tie → T = unbOperatorB E idℂ _)` on DiagH = ℓ²(ℕ,ℂ).
  Witness: T = `diagOp (fun _ => 0)` (zero operator on the finite-support core), E = `dirac 0`; D(T) = finiteSupp ⊆ ⊤ = D_E,
  the tie reads 0 = 0·⟪x,y⟫ (`offDiagIntegralB_dirac`), but T ≠ ∫λ dδ₀ since `yC = (2⁻ᵏ)ₖ ∈ D_E` is not finitely supported
  (`diagOp_zero_ne_unbOperatorB_dirac_zero_RM05`, via `congrArg UnboundedOperator.domain`).
  #print axioms, both: [propext, Classical.choice, Quot.sound]. Evidence: rm05_02_no_hsa_control.out.
- Reading: the one-sided strengthening of RM05-04 is TIGHT on its `hsa` side (kernel), and the landed two-sided clause is
  tight on its domain side (RM05-03, reasoned: the two-sided clause cannot be weakened past the one-sided inclusion, and the
  one-sided inclusion cannot be dropped — Dirichlet vs Neumann). Nothing in the landing needs changing.

## Duplicate / prose checks (both clean)
- No `→ Integrable (fun lam : ℝ => lam ^ 2)` one-sided variant and no `subset_tie`/`of_le_tie` name exists under PhysProof/
  (grep), so RM05-04 is new, not a duplicate.
- The only "redundant" claim in the landed prose is the ENERGY clause (BorelGradeUnbounded.lean:934), which is proved;
  no landed docstring claims the domain clause is droppable. No prose defect.

## VERDICT on MUT-05
- The finding's EVIDENCE reproduces (route kill; location exact; dim-1 argument sound; structural shape of a counter-model right).
- The finding's CLAIM is overstated in one respect: it presents the mutant's truth value as an "open question about the landed
  characterisation" that, if true, would let the domain clause be dropped. The question is settled by standard theory: the
  mutant is FALSE, the domain clause is load-bearing (RM05-03, REASONED; no kernel counter-model is reachable without
  Sobolev spaces or Kato's representation theorem).
- The finding's SUGGESTED FIX branch (a) asks for a proof of a false statement; branch (b) is correct but session-scale.
  Corrected fix: (optional) add the one-sided sharpening `representsBW_iff_subset_tie` (RM05-04, kernel-checked, tight by
  RM05-05) and a docstring sentence that the domain clause cannot be dropped (Dirichlet/Neumann). Corrected severity: low.
