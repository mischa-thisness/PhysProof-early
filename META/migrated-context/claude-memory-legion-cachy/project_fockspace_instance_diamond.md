---
name: project_fockspace_instance_diamond
description: "s653/s654 — Boson/FermionNParticleSpaceAlg are non-reducible defs for Sym/⋀ⁿ h ⟹ instance diamonds. s653 smul/sub flavor: rw [map_sum]/[map_smul]/[coe_sub] fail on defeq terms (bridge Eq.trans/erw/explicit-rfl). s654 NORM flavor: norm_coe won't fire across HilbertExteriorPower-vs-Completion instance head (bridge: defeq `change` to Completion-typed goal)."
metadata: 
  node_type: memory
  type: project
  originSessionId: 9cecf5d8-fd95-4d8d-a212-a6b1c50cecd9
---

**The trap.** `BosonNParticleSpaceAlg h n` is a **non-reducible `def`** for
`Sym[ℂ]^n h` (FockSpace.lean:317). It carries its OWN module/sub/smul instances
(from the `InnerProductSpace.Core` construction on it) that are **defeq to but
syntactically distinct from** `Sym[ℂ]^n h`'s native ones. The file's own
`gemini-suggest` comment flags this diamond as an open structural wart.

**Symptom (s653, proving `ccr`).** Rewrites that *look* like they must fire,
fail with "did not find an occurrence of the pattern" even though the printed
goal and printed pattern are character-identical:
- `rw [map_sum]` / `rw [map_smul]` (pushing `creationComponent`/`annihilationComponent`
  — bare LinearMaps — through a `Finset.sum` or a scalar `•`)
- `rw [coe_sub]` / `rw [UniformSpace.Completion.coe_sub]` (the `-` in the goal
  is `BosonNParticleSpace`'s `Sub` instance; `coe_sub`'s is `Completion`'s)

**Root cause.** `rw`'s terminal `rfl` runs at **reducible** transparency and
will NOT unfold the non-reducible `def`, so the syntactically-distinct (but
defeq) instances never reconcile. The same reason a final `rw` leaves an
"unsolved" alpha/instance residual that an explicit `rfl` then closes.

**The bridges (in increasing desperation):**
1. **`Eq.trans`** for the sum-push (HO-binder matching): `refine (map_sum (theHom) _ Finset.univ).trans ?_` — UNIFICATION, not syntactic matching, infers the summand `?f` from the goal LHS. Then `Finset.sum_congr rfl …` per term.
2. **`erw`** for the smul/coe rewrites: `erw [LinearMap.map_smul]`, `erw [← UniformSpace.Completion.coe_sub X Y]` — erw matches up to defeq, bridges the instance diamond.
3. **explicit `rfl`** (a standalone tactic, NOT rw's terminal): runs at DEFAULT transparency, unfolds the def, closes the alpha+instance residual erw leaves open.
4. For `LinearMap.comp`/`sub`/`smul • id` packaging: don't `rw [comp_apply]`/`[sub_apply]` (they fail on the diamond); unfold by **defeq** instead — `suffices key : … from LinearMap.congr_fun key x` + `show <applied form>`.

Also: `Fin.cons g v` written FRESH leaves its motive metavar `?m` unpinned
(higher-order unification of `α 0 = h`, `α i.succ = h`) → "type mismatch,
expected `(i:Fin n) → ?m i …`". Pin it with an ascription:
`(Fin.cons g v : Fin (n+1) → h)`. (Not a diamond, but a sibling FockSpace gotcha.)

**s654 — the NORM flavor (proving `car`).** `‖·‖` on `FermionNParticleSpace h n`
is `inferInstanceAs (NormedAddCommGroup (HilbertExteriorPower …))`
(FockSpace.lean ~2289) — a different INSTANCE HEAD than the `Completion` instance
that `UniformSpace.Completion.norm_coe` is stated against, though defeq. So after
the `completion_apply_coe` rewrite, `simp only [norm_coe]` / `rw [norm_coe]`
"made no progress" / "did not find pattern" — the norm wraps the term in the
WRAPPER's instance, not Completion's. **Fix: a defeq `change` of the WHOLE goal
to the Completion-typed form** (`change ‖((x : FermionNParticleSpaceAlg h n) :
UniformSpace.Completion (FermionNParticleSpaceAlg h n))‖ ≤ …`) re-synthesizes
Completion's norm instance, then `rw [norm_coe, norm_coe]` fires. Same principle
as the smul bridge (force the underlying-type view at default transparency), for
norms. `rw`-replacing only an inner subterm does NOT change the surrounding
`@norm _ inst _`'s `inst` arg — only `change`/`show` on the whole goal does.

**Carry-forward fix (proposed, not done — touches a load-bearing def):** make
`Boson/FermionNParticleSpaceAlg` `@[reducible]`, or align their instances with
`Sym`/`⋀`'s, so future Fock proofs don't pay the erw/rfl/change tax. Two
confirmed faces now (smul s653, norm s654); routes are localized + cheap per use,
which argues for leaving it until a 3rd consumer (the bounded-Fock-lift
extraction). Until then, every operator-level FockSpace proof inherits this. See
[[project_false_axiom_class]] (ccr/car surfaced both faces),
[[project_fockspace_blocker]], [[project_diagonal_spectral_arc]] (sibling
coercion/whnf gotchas).
