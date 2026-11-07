# Skeptic round 3: abstract Fredenhagen theorem — checkpoint log
Started 2026-11-06 21:29 MST. Subject: ../ (FredenhagenCore … FredenhagenFinal). Sources copied to src/
(sha256 in src.sha256), compiled into an initially empty build/ against main's oleans (build.sh).

## F1 (21:32) Recompile, first three modules
FredenhagenCore, Fredenhagen, FredenhagenOperator: exit 0 from empty build dir. Every #print axioms
in them reads [propext, Classical.choice, Quot.sound] (logs/*.out). Rest of the chain still compiling.

## F2 (21:33) Paper read (fredenhagen-1985.pdf, pp. 461-463)
Theorem: ℋ Hilbert, H selfadjoint, sp H ⊂ {0} ∪ [m,∞), m>0, Ω the unique normalized eigenvector of H
with eigenvalue 0, A,B bounded, [e^{iHt}Ae^{-iHt},B]=0 for |t| ≤ τ, τ>0. Then
|(Ω,ABΩ) − (Ω,AΩ)(Ω,BΩ)| ≤ e^{−mτ}{‖A*Ω‖‖BΩ‖‖AΩ‖‖B*Ω‖}^{1/2}.
Commutation is on the CLOSED interval |t| ≤ τ in the statement (proof text says boundary values
coincide for |Re z| ≤ τ, cut plane uses |Re z| < τ).

## F3 (21:36) Full recompile: all 11 modules exit 0 (logs/build-main.log)
94 `#print axioms` lines across logs/*.out, all exactly [propext, Classical.choice, Quot.sound]
(92 on one line, 2 wrapped). Only warnings: 4 deprecations in L3_Rate.lean. No sorry, native_decide,
axiom, extern, unsafe in sources (only `allowUnsafeReducibility` for local reducible attributes,
which the kernel ignores). Census: closure of fredenhagen_1985 = 48696 names; 14 hits in
FreeScalarComplexTimeCorrelation (symbol/cutoff lemmas), 0 Fock; detector control fires (298).
Colleague's "94 prints, 0 nonstandard" reproduced.

## F4 (21:38) Load-bearing refutations compiled: src/SkepticRefute.lean (exit 0, all 11 prints standard)
* `commute_closed_of_open` (τ>0): CommutesOnCollar on |t|<τ ⇒ commutation on |t|≤τ (weak matrix
  elements continuous by expOp_strong_continuity + expOp_adjoint; closure of Ioo). So the colleague's
  "Sharper form ... with commutation only on the open interval" (fredenhagen_centered/_open docstrings)
  is NOT a strengthening of the hypothesis: open and closed windows are equivalent for τ>0. Only the
  centered legs are a genuine sharpening. OVERSTATEMENT (cosmetic).
* `FredStatement H c w` = headline with rate c·m and window |t| ≤ w·τ. `fredStatement_one_one` (it is the
  headline), `fredStatement_of_le` (true for all H when 0<w, c≤w), `not_fredStatement_of_lt` (FALSE on
  the free Fock space when c>w>0; via support_load_bearing + free_gappedVacuum + my closure lemma).
  Mutant rate 2m = (2,1): `rate_two_m_false` PROVED FALSE. Mutant window τ/2 with rate m = (1,1/2):
  `half_window_full_rate_false` PROVED FALSE. Window τ/2 with rate m/2: `half_window_half_rate` true.
  Note: these two mutants are the same statement up to τ ↦ 2τ.
* Dropping nondegeneracy: `not_noNondegStatement` (ℂ², H=0). Dropping commutation:
  `not_noCommStatement` (ℂ², flip). Dropping support: `not_noSupportStatement` (free net at 4πm).
  All three negations are kernel proofs, so each clause is load-bearing.
* `fredenhagen_1985_without_mass_pos`: the headline with hm : 0<m DELETED still compiles (m ≤ 0 case
  by Cauchy-Schwarz on centered vectors + the t=0 commutation AB=BA). So 0<m is not load-bearing for
  truth; it only selects the nontrivial regime. Faithful to Fredenhagen (he states m>0), not a defect.

## F5 (21:39) Planted compile-fail mutants: src/SkepticMutantsFail.lean (olean deleted afterwards)
Colleague's own proof script under mutated statements. control_unmutated: compiles, standard axioms.
mutant_rate_two_m: Type mismatch (l.43). mutant_no_nondeg: `assumption` failed (l.56).
mutant_no_comm: `assumption` failed (l.68). mutant_half_window (|t|≤τ/2, rate m): application type
mismatch (l.82). mutant_half_window_half_rate (|t|≤τ/2, rate m/2): COMPILES, standard axioms, as it
should (weaker/rescaled theorem). Load-bearing status comes from F4's kernel refutations, not from these.

## F6 (21:42) Free-net witness genuine: src/SkepticWitness.lean (exit 0, standard axioms)
By rfl: vacuumState X = ⟪vacuum, X vacuum⟫; (theory m hm).vacuum = vacuumState; energyPVM =
momentumPVM.marginalPVMB 0; freeSpectralMeasure.pvm = energyPVM. Repo inputs print standard axioms:
local_observable_nonzero_control, zero_energy_eq_rankOne, above_threshold_eq_id_sub_rankOne,
coordinate_expOp_eq_poincare (energy group = net time translation), spectral_theoremB,
analyticOnNhd_glue. NEW `verbatim_nonvacuous`: for every τ>0 ONE instance meets every hypothesis of
fredenhagen_1985_verbatim jointly (free Hamiltonian ∫λ dE, its spectral measure, vacuum, local A,B)
with 0 < ‖cov‖ ≤ e^{-2πmτ}(legs)^{1/2}. Colleague had the pieces separately (freeHamiltonian_premises,
fredenhagen_1985_nonvacuous); joint form now checked. L3_Rate.lean byte-identical (sha256 d94dc1e9…)
to evidence/rate/L3_Rate.lean and all other copies; its HasCollarMassGap is the substantive collar
predicate, so support_load_bearing / my rate refutations rest on a real rate cap.

## F7 (21:43) Paper vs Lean, hypothesis by hypothesis
Hilbert space: H complete complex inner product space, no separability: same.
H selfadjoint: _1985 takes a BorelPVM E (equivalent by spectral_theoremB + unbOperatorB_isSelfAdjoint);
  _verbatim takes T, hsa and S : SpectralMeasureB T hsa (data, exists and is unique for nontrivial H).
sp H ⊂ {0}∪[m,∞): PVM clause E(({0}∪[m,∞))ᶜ)=0; verbatim clause on real spectral points of
  T.spectrum (standard resolvent-set definition); support_iff proves them equivalent. Same.
m>0: present in both. Not load-bearing for truth (F4).
Ω unique normalized 0-eigenvector: E{0} = |Ω⟩⟨Ω| with ‖Ω‖=1; verbatim: TΩ=0 and ker T ⊆ ℂΩ;
  zero_eq_iff proves equivalence. "Unique" read up to a scalar, the only consistent reading over ℂ.
A, B bounded: H →L[ℂ] H. Same.
[e^{iHt}Ae^{-iHt},B]=0 for |t| ≤ τ, τ>0: closed interval, expOp t = ∫ e^{itλ}dE (StonesTheorem
  expFun), `*` = composition. Exactly his. (Open window equivalent, F4.)
Conclusion: |⟪Ω,A BΩ⟫ − ⟪Ω,AΩ⟫⟪Ω,BΩ⟫| ≤ e^{−mτ}(‖A*Ω‖‖BΩ‖‖AΩ‖‖B*Ω‖)^{1/2}: exactly his prefactor
  and exponent; Mathlib inner is conjugate-linear in the first slot, as his (·,·).
Nothing missing; nothing extra except the S argument (always inhabited). fredenhagen_centered is
marginally stronger (centered legs), which his proof also gives implicitly.

## F8 (21:43) Kernel replay with the real leanchecker (check.sh, via `elan run`; module-local)
exit 0 for FredenhagenCore, Fredenhagen, FredenhagenOperator, FredenhagenBounded, FredenhagenControls,
FredenhagenFreeNet, L3_Rate, FredenhagenSharp, FredenhagenNet, FredenhagenFinal, SkepticRefute,
SkepticWitness (logs/leanchecker.log, logs/lc-*.out). Instrument control: src/SkepticCheckerControl.lean
adds `skepticBogus : False := True.intro` under debug.skipKernelTC; lean exit 0 and `#print axioms`
says "does not depend on any axioms" (so axiom prints alone cannot see this), while leanchecker exits 1
"declaration type mismatch". Bogus olean deleted afterwards. Replay is module-local: imported repo
oleans are not re-verified.
Note: calling the toolchain's leanchecker binary directly fails ("no default toolchain") because it
spawns `lean` through the elan proxy; `elan run leanprover/lean4:v4.36.0-rc2 leanchecker M` works.

## F9 (21:44) Core mutant
`collar_decay_geom_rate_two_false` (SkepticRefute): collar_decay_geom with rate 2μ is FALSE, refuted
by the repo's attained witness AnalyticCollarDecay.sharp at r=μ=1 (collar_decay_geom_attained).
SkepticRefute now 12 prints, all standard; leanchecker exit 0 after the change.

## F10 (21:45) bounded_generator_forces_zero
Statement: GappedVacuum E m Ω ∧ E(Ioi M)=0 ∧ CommutesOnCollar E τ A B (τ>0) ⇒ covariance = 0.
Mathematically right: with spectrum in [m,M] above the vacuum, both centered coefficients are entire
in complex time (bandCont), the identity theorem spreads the match from (-τ,τ) to all t, and
vector_form at every σ gives ‖cov‖ ≤ e^{-mσ}K → 0. Needs nondegeneracy (H=0 on ℂ² with flip is
bounded, commutes for all t, cov=1), which the statement has via GappedVacuum. Consequence: every
finite-dimensional / bounded instance has cov=0, so the headline's content lives only on unbounded
generators. No headline is vacuous: free_energy_unbounded, free_net_nonvacuous and my
verbatim_nonvacuous give unbounded instances with all premises and cov ≠ 0.

## F11 (21:46) Problems / overstatement in colleague notes (summary)
1. fredenhagen_centered docstring "Sharper form ... with commutation only on the open interval" and the
   M2 note presenting fredenhagen_open as a refinement: the open window is EQUIVALENT to the closed
   one for τ>0 (commute_closed_of_open). Only the centered legs are a real (small) sharpening.
2. fredenhagen_1985 docstring "as he states it": it is the PVM form. Operator wording is _verbatim;
   gappedVacuum_iff makes them equivalent, so wording only.
3. _verbatim takes S : SpectralMeasureB T hsa and writes e^{itT} as S.pvm.expOp. Benign (exists and
   unique for nontrivial H, group_generator_eq), but it is an extra argument relative to the paper.
4. 0<m is not load-bearing (fredenhagen_1985_without_mass_pos). Faithful to the paper; observation.
5. record-new.md calls the commutation candidate (|t|<r, operator norms, constant C) Fredenhagen's
   "literal premise"; his is |t| ≤ τ with vacuum legs. Equivalent window inside a strongly continuous
   representation, but a bare HKTheory has no continuity, so "literal" is loose.
6. Subject dir gained oleans at 21:28-21:32 from another process (not me); sources unchanged
   (sha256 -c OK at 21:44).
No mathematical error found. Every headline compiles from an empty build dir with standard axioms.
