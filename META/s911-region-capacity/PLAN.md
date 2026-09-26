# PLAN: a concrete physical witness for the confinement premise hBek (s911 region-capacity)

**Target.** `objectivity_geometrically_bounded` (ObjectivityBound.lean:340) takes
`hBek : (N:ℝ)·L ≤ bekensteinBound R E` as an unproved premise. The only in-tree "instance" is the
vacuous shape at :652, which chooses R = E = 1. The theorem has ZERO instantiations today. This
plan lands its first use, with hBek DERIVED from a model.

**Verdict.** Start from Route A: cavity modes, E computed in the record state and tied to the
setup's p, and an in-model counter-model. Its aggregate judge score is 165 (C 160, B 147). Graft
Route C's Wronskian lemma, so the frequency floor is a theorem about eigen-ODE data rather than a
defined spectrum. Graft Route B's every-state energy expectation on one real-diagonal operator.
Both judges' must-fix lists converge on exactly these parts.

**Synthesis insight.** Routes A/C and B formalized the two standard photonic qubit encodings of
ONE system. Land both on the same resonators:
- **Single-rail** (fragment = 0/1 occupation of a mode). The record can sit in the vacuum, so hBek
  holds only above an occupation threshold, and the dilute record FAILS inside the model.
- **Dual-rail** (fragment = one quantum in mode a or mode b). The quantum is always present, so
  hBek holds for EVERY state and every p.

Same geometry, same p, opposite outcome, kernel-checked. The load-bearing physics is therefore the
every-state 1/ℓ energy floor, not a choice of R or E.

**De-risked.** `probes/plan_skeleton.lean` (660 lines) went GREEN on the first try: rc=0, 0 sorry,
all 8 printed declarations [propext, Classical.choice, Quot.sound]. With lakefile options it has
0 errors and 7 style warnings. It covers every headline, witness, falsifier and disclosure below,
except the Gibbs port (a4, green separately) and the items marked optional.

## 1. Physical model

- **Region and resonators.** The region has circumscribing radius R. Fragment k : Fin N is carried
  by its own resonator: a segment of length ℓ_k inside the region, holding a massless field (c = 1)
  with ideal Dirichlet walls, such as a λ/2 transmission-line or Fabry–Pérot resonator.
- **Modes.** A mode is a C² solution of f'' = −k²f with f(0) = f(ℓ_k) = 0 and f ≢ 0. Its frequency
  is ω = |k| (ħ = c = k_B = 1).
- **Fragments.** Single-rail: {|0⟩, |1⟩} occupation of one eigenmode, H_k = diag(0, ω_k).
  Dual-rail: the one-quantum span of two DISTINCT eigenmodes (|k_a| ≠ |k_b|), H_k = diag(ω_a, ω_b).
- **Record.** `casBroadcastSetupH N p` for any p (DiagonalEntropy:249). Each fragment marginal is
  diag(p), which is the setup's own field: `(casBroadcastSetupH N p).ρ_S = diagonalDensityOperator p`
  holds by `rfl`.
- **E.** The COMPUTED Σ_k Re Tr(ρ_k H_k) of the excitation energy above the cavity vacuum.
  - Single-rail: evaluated in the record state, where it equals p₁·Σω (a theorem).
  - Dual-rail: evaluated for EVERY family of carrier states, so no E can be chosen.
  - No rest mass (the field is massless; rest mass is the vacuous escape) and no zero-point ½ω.
  - The 1-D Casimir energy −π/(24ℓ) per resonator is ABSORBED by the margin: it leaves ≥ (23/24)π/ℓ
    per dual-rail carrier and ≥ (11/24)π/ℓ per uniform single-rail carrier. Never write
    "E_exc ≤ Bekenstein's E".

## 2. Premises and why each is standard

There is no numerical premise, and no premise mentions L, N·L or E.
- **(P1) Geometry: ℓ_k ≤ 2R** (field of `Resonator R`). Any segment in a ball of radius R is at
  most the diameter. This is a necessary condition of containment and the only geometric input,
  a 1-D reduction (§8).
- **(P2) Dirichlet eigenmodes with ω = c|k|.** This is the textbook ideal-wall cavity. The floor
  π/ℓ ≤ |k| is a THEOREM (`dirichlet_mode_wavenumber_ge`, Wronskian invariants) for every
  nontrivial C² solution. It is not A's or B's defined spectrum (n+1)π/ℓ. The ODE is stated on all
  of ℝ, which loses no generality because solutions extend; the docstring must say so.
- **(P3) Encoding.** Single-rail and dual-rail are standard photonic encodings (Chuang–Yamamoto,
  KLM). The two-level truncation is a modelling choice and must be stated.
- **(P4) Identification by the shared index Fin N.** QDarwinismSetup (Redundancy.lean:202) has no
  Hamiltonian and no marginals. This oracle-level witness depth is disclosed, as for every
  existing instance.
- **(P5) Single-rail regime hypothesis `hreg : H p ≤ π²·p.prob 1`.** It depends on the record alone,
  not on R, ℓ or E, so it is not hBek in disguise. It is discharged for the uniform record
  (ln 2 ≤ π²/2, margin 7.1×), and the counter-model in §6 shows it is load-bearing.

## 3. Derivation (kernel-checked in plan_skeleton.lean)

1. The Wronskian lemma gives |k| ≥ π/ℓ_k ≥ π/(2R) (`Resonator.floor`).
2. Dual-rail: `energy_floor_diag` gives π/(2R) ≤ Re Tr(ρH_k) for every ρ. Summing,
   2πR·E ≥ π²N ≥ N·ln 2 ≥ N·H(p). R cancels, so this holds for every R, every array and every state.
3. Single-rail: 2πR·p₁Σω ≥ π²p₁N ≥ N·H(p), using hreg.
4. hsys, hAL, hcap (with L = H p) and hne are discharged on casBroadcastSetupH N p for any
   nondegenerate p, so the target theorem fires with nothing left but model data.

## 4. Lean statements, in landing order

**L1. `PhysProof/Physics/Quantum/DirichletBox.lean`** (new; Mathlib + Util.AssertPureKernel).
Ported from probes/DirichletMode.lean.
- `theorem dirichlet_mode_wavenumber_ge (L k : ℝ) (hL : 0 < L) (f : ℝ → ℝ) (hf : ContDiff ℝ 2 f)
  (hode : ∀ x, deriv (deriv f) x = -(k ^ 2) * f x) (h0 : f 0 = 0) (hLz : f L = 0)
  (hne : ∃ x ∈ Set.Icc 0 L, f x ≠ 0) : Real.pi / L ≤ |k|`
  - Optionally rewrite the k = 0 `exfalso` as `absurd`. The detector does not flag it (F3).
- `structure DirichletEigenmode (L : ℝ)` with fields k f hf hode h0 hL hne, and
  `DirichletEigenmode.freq_ge (hL : 0 < L) m : Real.pi / L ≤ |m.k|`.
- `sin_deriv2`, `sinMode L (hL : 0 < L) (n : ℕ) : DirichletEigenmode L`, `sinMode_abs_k :
  |(sinMode L hL n).k| = ((n:ℝ)+1) * Real.pi / L` (existence witnesses only).
- Optional: `dirichlet_mode_quantized : ∃ n : ℤ, n ≠ 0 ∧ k * L = n * Real.pi`, factored out of the
  same proof. It justifies HydrogenSpectrum.boxEnergy and has not been probed separately.

**L2. `PhysProof/Foundations/QuantumDarwinism/DiagonalEnergy.lean`** (new; imports DiagonalEntropy).
It holds ONE real-diagonal operator; A's `diagRealOp` and B's `diagHam` were identical.
- `diagRealOp (h : Fin d → ℝ)`; `diagonalOp_eq_diagRealOp p : diagonalOp p = diagRealOp p.prob := rfl`;
  `energyExp ρ H := (LinearMap.trace ℂ _ (ρ.op ∘ₗ H)).re`; `energyExp_diag`, `sum_diag_weights`,
  `diagonal_weight`.
- `energy_floor_diag ρ h lam (hfl : ∀ i, lam ≤ h i) : lam ≤ energyExp ρ (diagRealOp h)`.
- `energyExp_diagonal p h : energyExp (diagonalDensityOperator p) (diagRealOp h) = ∑ i, p.prob i * h i`.

**L3. `DiagonalEntropy.lean`, appended after `casBroadcastH_plateau`** (tracked edit; each lemma
once, where there are now 5 probe copies).
`casBroadcastH_arakiLieb`, `casBroadcastH_cap : S_fragment F ≤ F.card * H p`,
`casBroadcastH_ne (hN : 1 ≤ N) (hδ0 : 0 ≤ δ)`, `casBroadcastH_minSufficientFraction`,
`casBroadcastH_redundancy (hH : 0 < H p) … : redundancy (casBroadcastSetupH N p) δ = N`.

**L4. `PhysProof/Foundations/QuantumDarwinism/RegionCapacity.lean`** (new). Imports:
ObjectivityBound, DiagonalEntropy, DiagonalEnergy, InformationTheory.CrossEntropyKL,
Physics.Quantum.DirichletBox, Util.AssertPureKernel.
- **§A Model.**
  - `structure Resonator (R) := (ℓ) (hℓ : 0 < ℓ) (hℓR : ℓ ≤ 2 * R)`, with
    `Resonator.floor r (m : DirichletEigenmode r.ℓ) : π/(2R) ≤ |m.k|`.
  - `SingleRail R extends Resonator R := (m : DirichletEigenmode ℓ)`, with `ω := |m.k|` and `ω_ge`.
  - `DualRail R extends Resonator R := (a b : DirichletEigenmode ℓ) (hab : |a.k| ≠ |b.k|)`, with
    `ham := diagRealOp ![|a.k|, |b.k|]` and `DualRail.energy_ge c ρ : π/(2R) ≤ energyExp ρ c.ham`
    for EVERY ρ.
- **§B Energies.**
  - `occupationHam ω := diagRealOp ![0, ω]`.
  - `singleRailEnergy p c := ∑ k, energyExp (diagonalDensityOperator p) (occupationHam (c k).ω)`,
    with `singleRailEnergy_eq : = p.prob 1 * ∑ k, (c k).ω`.
  - `casBroadcastSetupH_ρ_S : (casBroadcastSetupH N p).ρ_S = diagonalDensityOperator p := rfl`.
  - `dualRailEnergy ρ c := ∑ k, energyExp (ρ k) (c k).ham`.
- **§C hBek derived.**
  - `sum_floor`, and `H_two_le_log_two p : H p ≤ log 2` (via `H_le_log_card`).
  - `hBek_dualRail R hR (c : Fin N → DualRail R) ρ : (N:ℝ) * Real.log 2 ≤ bekensteinBound R (dualRailEnergy ρ c)`.
  - `hBek_singleRail R hR c p (hreg : H p ≤ Real.pi ^ 2 * p.prob 1) : (N:ℝ) * H p ≤ bekensteinBound R (singleRailEnergy p c)`.
- **§D Headlines.**
  - **HEADLINE** `dualRail_objectivity (N) (hN : 1 ≤ N) (p) (hH : 0 < H p) (δ) (hδ0 : 0 ≤ δ) (hδ1 : δ < 1) (R) (hR : 0 < R) (c : Fin N → DualRail R) (ρ) :
    redundancy (casBroadcastSetupH N p) δ * ((1 - δ) * (casBroadcastSetupH N p).system_entropy) ≤ 2 * bekensteinBound R (dualRailEnergy ρ c)`.
    It holds for every p and every state, with no physics hypothesis. The docstring cites the
    corollary ρ := fun _ => diagonalDensityOperator p.
  - `singleRail_objectivity (… hreg …)`, the regime theorem, against `singleRailEnergy p c`.
  - `singleRail_objectivity_uniform` (p = uniformTwo; hreg discharged by `log_two_le_pi_sq_half`).
- **§E All-regime single-rail** (a4 ported onto SingleRail): `gibbsTwo`, `crossEntropy_gibbsTwo`,
  `H_le_gibbs`, `gibbs_correction_small`; `hBek_singleRail_gibbs : N·H p ≤ bek R (singleRailEnergy
  p c) + N·log(1 + e^{-π²})`; `singleRail_objectivity_corrected` (every p, via
  `redundancy_le_of_capacity`; correction explicit, not smuggled into E). Label β = 2πR a
  Gibbs-variational INPUT (Bisognano–Wichmann analogy), NOT Casini's modular Hamiltonian.
- **§F witnesses, §G falsifiers, §H disclosures:** see §5–§7.

**L5. `PhysProof.lean` root.** Import the three modules (DirichletBox in the Physics.Quantum
block, the other two after :341). Add `assert_no_sorry` + `assert_pure_kernel` in the ROOT
(gate-blind-spot rule) on the
Wronskian lemma, `energy_floor_diag`, `energyExp_diagonal`, both hBek lemmas, the four headlines,
`_corrected`, the three falsifiers and the disclosures.

**L6. Doc surfaces** (tracked edits in the landing session).
- ObjectivityBound.lean:351-355: the hBek comment ("glue the tree does not yet build") should point
  to RegionCapacity for the 1-D resonator model, while still noting that
  `bekenstein_constrains_causet_size` is a different, untouched claim.
- BekensteinBound NARRATIVE (:156): add a cross-reference.
- RegionCapacity NARRATIVE: §1, §7, §8 and the :652 contrast.
- `Papers/objectivity-geometry/index.html:383-388`: FLAG for the next paper revision (papers-index
  skill); do not edit it this session.

## 5. Non-vacuity controls (kernel-checked in plan_skeleton)

- `sinMode L hL n` inhabits `DirichletEigenmode L` for every L > 0 and n.
- Witnesses on `chordResonator R hR` (ℓ = R, placeable as N disjoint parallel chords; renamed from
  the skeleton's `chord`): `chordSingle` (mode 1) and `chordDual` (modes 1, 2; `hab` PROVED). This
  repairs judge_merge's `⟨fundamentalMode, fundamentalMode⟩`, a degenerate one-mode "qubit" with a
  stale "first overtone" docstring.
- An N = 3 `example` instantiates `dualRail_objectivity` at δ = ½.
- One resonator per fragment removes the "N copies of one mode = one qubit" defect (J5/F7)
  structurally. Distinctness is needed only inside a dual-rail carrier. If a single multi-mode
  cavity is ever added, use `Function.Injective (fun j => |k j|)`, not the judges'
  `Function.Injective k`, because k and −k are the same mode.

## 6. Can-fail controls (the witness is not true by construction)

- **`singleRail_dilute_breaks` (IN-MODEL).** Take N `chordSingle` resonators and p = diluteDist 40
  (q = e^{-40}). Every model field holds, yet the δ = 0 CONCLUSION is FALSE:
  4π²qN < 39.7qN < 40qN ≤ N·H(p). It replaces a2's thin-margin version (20 vs 19.74, on N
  crossing diameters) and proves hreg load-bearing.
- **`dualRail_dilute_holds` (CONTRAST).** Same geometry, same dilute p: the conclusion HOLDS.
- **`dualRail_leak_breaks` (MODIFIED MODEL).** Segments of 100R, outside the region, with carriers
  in the record's uniform state: the conclusion is FALSE. The threshold is 6π²R/ln2 ≈ 85R.
- **Optional `singleRail_leak_breaks`.** a2's 40R case on `sinMode (40*R) _ 0`; the threshold is
  2π²R/ln2 ≈ 28.5R.
- **Documented only.** Species: ln d > π² for d ≳ 1.9·10⁴ breaks the margin, but only with a
  degenerate level the model does not contain, so it must NOT be called "realizable". Also slow
  light (v < 0.14c at ℓ = 2R), and zero modes under Neumann or periodic walls (E = 0).

## 7. Disclosures, as theorems (memory: disclaimer_is_not_a_fix)

- **`dualRail_geometry_not_binding`** (green): N(1−δ)H(p) < 2·bek. Here the trivial R_δ ≤ N already
  implies the conclusion, so geometry does NOT bind. The witness proves JOINT SATISFIABILITY of all
  six premises in a physical model, not sharpness. Never market it otherwise.
  Land the single-rail uniform analogue too (port judge_honesty's `geometric_weaker_than_trivial`).
- **Headline docstrings must state:** the accounting (§1), the witness depth (P4), the 1-D scope,
  "regime theorem, not 'Bekenstein proved'", and the ObjectivityBound:652 contrast.

## 8. What stays open (no new `sorry` lands; everything is named)

**Named hypotheses:** `hreg` (P5) and `hH : 0 < H p` (nondegenerate record, = hsys). **Named open
questions** (RegionCapacity NARRATIVE + journal): (1) 3-D floor λ₁(Ω) ≥ λ₁(B_R) = π²/R² by domain
monotonicity, which would double the margin and drop the 1-D reduction; (2) a floor over all Fock
states / arbitrary wavepackets needs the Rayleigh quotient (Wirtinger), and a3's Wirtinger `sorry`
stays OUT; (3) no subset partial trace, so fragment marginals are not derived from a constructed
global state; (4) binding regime S(ρ_S) > 2L/(1−δ) needs a multi-bit system; (5)
`bekenstein_constrains_causet_size` untouched (a different claim); (6) the modular reading of
β = 2πR is not derived; (7) pure GHZ (a7) deferred, since it needs a tracked extraction of the
anonymous hAL/hcap from `broadcastQubit_objectivity_bound`.

## 9. Not landing (decided)

C's horizon relabelling (Foundations→Validation import; a relabelling). B's generic
`ConfinedCarriers N c` and its Kato/3-D variants (conditional-form, `ofPerCarrierHBek`). a3's
Wirtinger sorry and the 3-D slab. C's `branchEnergy := (Σ|k|)/2` (a chosen-E escape, per
judge_misuse). A's `CavityEmbedding` with `mode : Fin N → ℕ` (a defined spectrum).

## 10. Must-fix ledger (both judges)

ODE lemma load-bearing → L1 + `Resonator.floor`. Distinct modes / separate cavities → per-fragment
`Resonator`, `DualRail.hab` (§5). One-mode witnesses dropped (`fundamentalModeEnv`, a1's
ω≡π/(2R) not ported). Regime collapse → §7 theorems. E tied to p, never a hardcoded ½ →
`singleRailEnergy p` + `casBroadcastSetupH_ρ_S`; dual-rail for every ρ. Regime theorem beside the
in-model counter-model → §4 D + §6. Casimir wording → §1. ConfinedCarriers conditional → not
landed. Species wording → §6. Root guards → L5. One diagonal operator → L2. hcap/hne once → L3.
a2's stale "20R" header → not ported. Doc surfaces → L6.

## 11. Size, session, validation

- **Size.** DirichletBox ~190, DiagonalEnergy ~140, DiagonalEntropy append ~90, RegionCapacity
  ~520, root guards ~30, doc edits ~20: about **950 LOC** in total.
  RegionCapacity = skeleton §4–§9 ~330 + Gibbs ~70 + docs ~80 + tests ~40. ~730 already green.
- **Session.** ONE (LAND regime; mechanical port of green code + docs); a 2nd only on build/integrity collision.
- **Validation.** `scripts/lake-build.sh PhysProof.Foundations.QuantumDarwinism.RegionCapacity`,
  then a full `lake build` (the root `#lint` gate passed on probe copies, F6); `make conditional-form
  exfalso axiom-discharge vacuous`; `make axiom-carriers` before `warrant-empty`; `make integrity`
  only at close-out, in a quiet window.
- **Commit/cleanup.** Commit by pathspec (`git commit -- <paths>`), because the index is shared
  and e4326b763 swept META mid-run. Clear the 7 style lints. Keep plan_skeleton.lean and its .out
  files.

## 12. Literature

- Bekenstein (1981) *PRD* 23, 287: E includes rest mass, not used here (confident). Casini (2008)
  *CQG* 25, 205021: vacuum-subtracted S, E (confident). Bisognano & Wichmann (1975) *JMP* 16, 985:
  modular temperature, analogy only (confident).
- Bousso (2002) *RMP* 74, 825 (confident; section unverified). Bousso (2004) JHEP 0402:025,
  hep-th/0310148, species (fairly confident). Page (2000) gr-qc/0005111 (identifier UNVERIFIED).
- Chuang & Yamamoto (1995) *PRA* 52, 3489, dual-rail (fairly confident). Knill, Laflamme & Milburn
  (2001) *Nature* 409, 46 (confident). Milton (2001) *The Casimir Effect*, World Scientific, 1-D
  −π/(24ℓ) (confident; page unverified). Zurek (2009) *Nat. Phys.* 5, 181 (confident).

**Provenance.** Logs: route-{cavity,spins,intree}.md, judge-honesty.md (J1–J7),
judge-feasibility.md (F1–F9), synthesis.md (S0–S12). Probes: plan_skeleton.lean (+ .out,
.lakeopts.out), judge_merge, judge_distinct_modes, judge_honesty, judge_misuse, a2, a4, a5,
DirichletMode.
