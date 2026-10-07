# SKEPTIC 2 — attempt to refute PROVABLE_AS_STATED_DEGENERATE on Wightman_massGap_implies_OS_massGap

## S2-1 — re-run of the agent's probes (copied to skeptic2/)
- `skeptic2/WallProbe.lean` -> EXIT=0; every `#print axioms` = [propext, Classical.choice, Quot.sound] (12 decls).
- `skeptic2/SingletonProbe.lean` -> EXIT=0; same three axioms (4 decls). Only linter warnings.
- Freshness: OsterwalderSchrader.lean / Reconstruction.lean clean in git; both oleans newer than sources
  (OS olean 17:45 vs src 2026-08-09; Reconstruction olean 18:10 vs src 17:33). No `.lean` in `git status`.
- Read the definitions myself: `SchwingerFunction n := (EuclideanSpace ℝ (Fin (4n)) → ℝ) → ℝ` (OS.lean:227);
  `schwinger_linear` and `euclidean_covariance` quantify over ALL `f` (OS.lean:420-443); `OSTheory` has 8 fields
  (schwingerFn + 7 Props), so `cases`/`subst`/`rfl` in `OSTheory_eq_trivial` is legitimate proof irrelevance.
  `hasMassGap Δ := 0 < Δ ∧ ∃ C K, (∀ f, S₂ f = ∫ K·f) ∧ ∀ x y, |K(x,y)| ≤ C e^{-Δ|x⁰-y⁰|}` (OS.lean:666) — no `0 < C`,
  no integrability, so `K = 0` works once S₂ = 0.

## S2-2 — independent probe `skeptic2/Skeptic2Probe.lean` (EXIT=0, kernel three only)
- `#print axioms PhysProof.Wightman_massGap_implies_OS_massGap` = [propext, sorryAx, Classical.choice, Quot.sound]:
  the olean carries the live sorry'd wall, so the probes are not elaborating against a stale close.
- `wall_type_is_source_reading` (rfl): `type_of% @Wightman_massGap_implies_OS_massGap.{u,v}` is definitionally
  `∀ {FI} [Fintype] [DecidableEq] {H} [NACG] [IPS ℂ] [Complete] (qft) Δ, 0 < Δ → qft.hasMassGap Δ → ∃ os : OSTheory, os.hasMassGap Δ`,
  with `OSTheory = PhysProof.OSTheory`. No missed binder, instance or hypothesis touches the conclusion.
- Independent route (none of WallProbe's antiDeriv/shiftVec/transl_coord): `OSTheory_schwinger_one_eq_zero :
  ∀ os n, 0 < n → os.schwingerFn n (fun _ => 1) = 0`, via the explicit coboundary `1 = F − F∘T`, `F x = ⌊x₀⌋`,
  `T = euclideanTransformTestFn n 1 e₀` (`transl_Ffloor`). Uses only `schwinger_linear` + `euclidean_covariance`.
  This re-derives the mechanism of the agent's collapse from a second construction (special case g = 1).
- Boundary: `OSTheory_S0_one_ne_zero` (S₀(1) = 1) and `OSTheory_nonempty` — the collapse stops at n = 0, OSTheory
  is consistent and nonempty, so the universal statements are not vacuous.

## S2-3 — mutant control `skeptic2/MutantControl.lean` (EXIT=1, as required)
`os.schwingerFn 0 (fun _ => 1) = 0` (the collapse with `0 < n` dropped) fails: "unsolved goals". The runner reports
failure, so EXIT=0 on the agent's probes is not an instrument artefact, and the `0 < n` side condition is load-bearing.

## S2-4 — knock-on claims
- (a) tripwire: the in-tree docstring (Reconstruction.lean ~2100) says a strengthening of *either* `OSTheory` or
  `hasMassGap` that stops the zero-kernel theory from counting means the wall "has become honestly attackable". The
  verdict's correction is right and in fact understates it. By `OSTheory_eq_trivial`, if `hasMassGap` is
  strengthened so that trivialOSTheory fails it, no OSTheory satisfies it and the wall becomes false. If instead
  OSTheory gains a Prop field that trivialOSTheory fails, while linearity and covariance still range over all
  functions, OSTheory becomes empty and the wall is again false. Only changing the test-function domain makes the
  wall attackable. This is one logical step from the compiled `OSTheory_eq_trivial`; not compiled separately.
- (b) The s803 note (OS.lean ~836-870) still says in the tree that the "S₂ ≡ 0" claim "is not established here and is
  not obviously true". This is now contradicted for every OSTheory, which makes it a prose-repair item. grep finds no
  in-tree OSTheory-collapse theorem; the s919 lemma lives only in META/s919-scope/.../OSInputDecorative.lean and takes `hgap`.
- (c) siblings: not re-audited by me either (UNCHECKED). For example, `os_reconstruction_with_mass_gap_and_nontriviality_axiom`
  quantifies over `_os : OSTheory`, so it is now its trivialOSTheory instance at every Δ > 0. s919's
  `os_reconstruction_axiom_iff_existence` already covers that reduction.

## Verdict of SKEPTIC 2
NOT REFUTED. PROVABLE_AS_STATED_DEGENERATE is supported by compiled evidence: two re-runs plus an independent route,
the statement-identity check, the olean-currency check and a mutant control. The reclassification follows: this is a
statement finding at the `OSTheory` level and an owner decision, not genuine open mathematics. `wall_provable` must not
be landed as a genuine close.
UNCHECKED, as for the agent: the satisfiability of `qft.hasMassGap Δ` (not load-bearing); whether the Schwartz-domain
restatement removes the collapse; the sibling consumers.
