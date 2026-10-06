# freescalar-sign: integration follow-ups (s919, patch mode)

These are input notes for the orchestrator. The tree was not edited: no commit, no make
and no emit. Everything listed was compiled with
`bash META/s919-scope/repair/freescalar-sign/compile.sh <file>`, which is `probe.sh` plus
the lakefile `leanOptions` passed as `-D`. Run `run_all.sh` to rebuild every artefact.

## 0. What is here

| file | role | result |
|---|---|---|
| `ScalarFieldPristine.lean` | verbatim copy of the tree file (`cmp`-identical) | EXIT 0, 15 warnings (baseline) |
| `ScalarFieldPatched.lean` | sign-repaired full copy | EXIT 0, the same 15 warnings, 0 new |
| `freescalar-sign.patch` | unified diff with real repo paths | `git apply --check` OK from repo root; applying it reproduces `ScalarFieldPatched.lean` byte-for-byte |
| `ScalarFieldPatchedAxioms.lean` / `ScalarFieldPristineAxioms.lean` | each copy plus a `#print axioms` appendix (measurement only, not in the patch) | EXIT 0 / EXIT 0 |
| `RefutationReplay.lean` | patched copy plus SpectralSign.lean (namespaced `SpectralSignReplay`, its `open private` line dropped) | EXIT 1, exactly ONE error, at the old time-shift lemma (see §6) |
| `ScalarFieldSignDefect.lean` | **the frozen record module** to land | compiled as `RecordCheck.lean` (patched copy plus record): EXIT 0, 0 diagnostics in the record |
| `FreezeCheck.lean` | record §0–§6 against the REAL pre-s919 tree module, plus `rfl` freeze checks and live forms | EXIT 0, 0 diagnostics |
| `closures_*.txt` | extracted `#print axioms` results | see §5 |

Approach chosen: the INVERSE transform (`𝓕⁻`) evaluated on the forward shell `(ω_p, p⃗)`.
It is one of the two approved options and the minimal one: the embedding, its temperate
growth and `compCLM` are reused unchanged. For real `f`, `𝓕⁻f(ω,p) = 𝓕f(-ω,-p)`. The other
option, `𝓕f(-ω,p)`, differs from this one only by the unitary `p ↦ -p` on `L²(dΩ)`. The
forward cone is symmetric in `p⃗`, so W3 is unaffected. The kernel-checked relation
`FreeScalarSignDefect.fwdShellFn_eq_conj` states that the pre-s919 wave function is the
complex conjugate of the repaired one.

## 1. Statements: the gap question (`hasMassGap m` vs `2πm`)

**No statement had to change.** `freeScalarField_massGap` (and the `free_scalar_has_mass_gap`
restatement, Targets/YangMillsMassGap.lean:835) is conditional-form: its conclusion
`hasMassGap m` is packaged from its two spectral hypotheses. After the repair:

- **Kernel-checked** (`FreeScalarSignDefect.repaired_oneParticle_energy_ge`): any `U`, `P`
  satisfying vacuum invariance, covariance and the Stone tie give, for `ψ = a†(f̃)Ω`,
  `ψ ∈ dom P₀`, `P₀ψ = a†(2πω f̃)Ω` and `Re⟨P₀ψ,ψ⟩ ≥ 2π m ‖f̃‖²`.
- **Paper-level, not kernel-checked:** in the intended model `σ(P₀) = {0} ∪ [2πm, ∞)`.
  `HasGap Δ` (no spectrum in `(0,Δ)`, some in `[Δ,∞)`) therefore holds for EVERY
  `Δ ∈ (0, 2πm]`. `hasMassGap m` stays TRUE there but is not sharp; the sharp value is `2πm`.

**Decision for the owner, not taken:** whether to add a sharp companion
`hasMassGap (2 * Real.pi * m)`, or a sharpness clause (`E((0,Δ)) ≠ 0` for `Δ > 2πm`), or to
rescale the mass shell to `ω/(2π)` so the gap reads `m`. Each changes or adds statements, so
each needs approval. The patch changes prose only. It adds normalisation notes to the module
doc, item 5, and to the `freeScalarField_massGap` docstring.

Statements whose ELABORATED meaning changed while their text did not:
`freeScalarField_covariance_axiom` (through `segalFieldFn`), `segalFieldFn`,
`massShellRestriction(_Fn/_Schwartz)`, and every theorem stated with them, e.g.
`freeScalarField_twoPoint`. Its docstring claim `W₂ = ∫ e^{-ip·(x-y)} dΩ` (positive
frequency) is now CORRECT up to 2π. Before the repair the pairing produced the conjugate
(negative-frequency) kernel.

## 2. Root pins to add to `PhysProof.lean`

Land the record at `PhysProof/Physics/QFT/FreeField/ScalarFieldSignDefect.lean` (namespace
`PhysProof.FreeScalarSignDefect`), then add the import next to line 243:

```lean
import PhysProof.Physics.QFT.FreeField.ScalarFieldSignDefect
```

Pins (append in the s919 section, e.g. after the gauge-refutation pins near line 1047):

```lean
-- s919 free-scalar sign repair: massShellRestrictionFn now evaluates 𝓕⁻ on the forward
-- shell (positive energy). The pre-s919 forward-transform family is kept as a frozen,
-- hypothesis-form kernel record in ScalarFieldSignDefect.lean.
assert_pure_kernel PhysProof.massShellRestrictionFn_timeTranslation
assert_pure_kernel PhysProof.massShellRestriction_nonzero
assert_pure_kernel PhysProof.FreeScalarSignDefect.fwdShellFn_timeShift
assert_pure_kernel PhysProof.FreeScalarSignDefect.L2_quot_tendsto
assert_pure_kernel PhysProof.FreeScalarSignDefect.massShellRestrictionFn_not_forwardPhase
assert_pure_kernel PhysProof.FreeScalarSignDefect.fwdShellFn_eq_conj
assert_no_sorry PhysProof.FreeScalarSignDefect.pre_s919_free_scalar_axioms_inconsistent
assert_no_sorry PhysProof.FreeScalarSignDefect.repaired_oneParticle_energy_ge
```

The two `assert_no_sorry` lines carry `bosonGramPerm_cons_laplace` in the closures measured
here. The tree's working copy of FockSpace.lean (uncommitted, another s919 workflow) retires
that axiom to a private theorem; see PhysProof.lean:1063 in the working tree. My probes
linked the FockSpace olean of 2026-10-05 21:16, from BEFORE that retirement. After the
integrated build, re-run `#print axioms`. If both closures are the kernel three, upgrade
both lines to `assert_pure_kernel`. Do not upgrade them without that measurement.

No `assert_axiom_retired` applies: the patch adds and removes no axiom.

## 3. `PhysProof/Axioms/MathLibDebt.lean` ledger edits

The ScalarField private-axiom count is unchanged at 15. These are prose-only edits.

- **:873** replace
  `      -- with spectrum {0} ∪ [m, ∞) (Reed-Simon Vol. II Prop X.45),`
  with
  ```
      -- with spectrum {0} ∪ [m, ∞) (Reed-Simon Vol. II Prop X.45; {0} ∪ [2πm, ∞)
      -- in this library's 2π-normalised Fourier convention, s919),
  ```
- **:898–899** replace
  ```
      --     ω(p) = √(p² + m²) ≥ m — this is where the mass gap m of
      --     the free theory is actually located.
  ```
  with
  ```
      --     ω(p) = √(p² + m²) ≥ m — this is where the mass gap m of
      --     the free theory is actually located (generator 2πω(p) ≥ 2πm
      --     under Mathlib's 2π-normalised kernel, s919).
  ```
- **after :944** (covariance entry, after `-- citation always claimed.`) insert
  ```
      -- s919 (sign repair): under the pre-s919 forward-transform convention of
      -- `massShellRestrictionFn` (𝓕 on the forward shell) this axiom, with
      -- vacuum_invariant + translations_generated + jointSpectralMeasure +
      -- spectralCondition, derived False: kernel record
      -- `FreeScalarSignDefect.pre_s919_free_scalar_axioms_inconsistent`
      -- (ScalarFieldSignDefect.lean, frozen hypothesis form). The def now uses
      -- 𝓕⁻. This axiom's TEXT is unchanged; its elaborated statement (through
      -- `segalFieldFn`) changed. A paper-level model of the repaired family exists
      -- (below), so the entry stays build-queue work, not a refuted member.
  ```
- **:950–951** replace
  ```
      --     rep acting on smeared solutions f̃ = restriction of f̂ to H_m
      --     (WignerRep.lean above supplies the one-particle action).
  ```
  with
  ```
      --     rep acting on smeared solutions f̃ = 𝓕⁻f restricted to H_m
      --     (WignerRep.lean above supplies the one-particle action
      --     (u(a,A)h)(p) = e^{+2πi⟨a,ι(p)⟩} h(φ_Λ(p)), ι(φ_Λ p) = Λᵀι(p); s919).
  ```

## 4. `.refuted-axioms.json`

**Do NOT add the five free-scalar names to `axioms[]` or `retired[]` under their own
names.** After the repair they are still declared and believed true. The registry is keyed
by NAME, but the refuted object is the pre-s919 STATEMENT.
`scripts/detect-refuted-called-debt.py` scans both `axioms[]` and `retired[]` names and
would flag their live "Mathlib debt axiom" docstrings. The classifier would bucket every
consumer of a name in `axioms[]` as `warrant_empty`, which is wrong after the repair. The
landing workflow `freescalar-refute` drafted the pre-fix world. If its integration proposes
an `axioms[]` registration, it must not land together with this repair.

The recommended record is one `retired[]` entry under a synthetic, non-identifier name, so no
name-keyed scanner matches live text:

```json
{
  "name": "freeScalarField_axiom_family@pre-s919",
  "file": "PhysProof/Physics/QFT/FreeField/ScalarField.lean",
  "refuted_session": 919,
  "joint_members": [
    "freeScalarField_vacuum_invariant_axiom",
    "freeScalarField_covariance_axiom",
    "freeScalarField_translations_generated_axiom",
    "freeScalarField_jointSpectralMeasure_axiom",
    "freeScalarField_spectralCondition_axiom"
  ],
  "refutation": "s919 axiom sweep (scout SpectralSign.lean, verifier SpectralCondAttribution.lean): with the pre-s919 massShellRestrictionFn = 𝓕(f_ℂ)(ω_p,p) (Mathlib kernel e^{-2πi⟨x,ξ⟩} on the FORWARD shell) a time shift multiplies f̃ by exp(-2πitω_p); covariance at the vacuum + vacuum invariance force U(te₀)a†(f̃)Ω = a†(e^{-2πitω}f̃)Ω, the Stone tie makes P₀a†(f̃)Ω = a†(-2πωf̃)Ω with Re⟨P₀ψ,ψ⟩ ≤ -2πm‖f̃‖² < 0, while the spectral condition + the first-moment tie of the joint spectral measure force Re⟨P₀ψ,ψ⟩ ≥ 0. JOINT: each of spectralCondition, covariance, translations_generated is refuted by the rest (verifier V4/V4'); no single member is the culprit.",
  "refutation_decls": ["pre_s919_free_scalar_axioms_inconsistent"],
  "refutation_namespaces": ["FreeScalarSignDefect"],
  "restated_session": 919,
  "restated_date": "2026-10-06",
  "resolution": "RESTATED, not deleted (owner-approved s919 repair): def massShellRestrictionFn now evaluates the INVERSE transform 𝓕⁻ on the forward shell, so a time shift multiplies f̃ by exp(+2πitω_p) (massShellRestrictionFn_timeTranslation, pure kernel) and the same derivation yields Re⟨P₀ψ,ψ⟩ ≥ 2πm‖f̃‖² (FreeScalarSignDefect.repaired_oneParticle_energy_ge). The axiom TEXTS are unchanged; covariance's elaborated statement changed through segalFieldFn. The record is FROZEN: fwdShellFn/fwdShellL2/fwdSegalFieldFn are local copies of the pre-s919 definitions, verified definitionally equal (rfl) to the pre-s919 library at freeze time (META/s919-scope/repair/freescalar-sign/FreezeCheck.lean, which also type-checks the live form against the library's own private axioms), so the hypothesis-form theorem keeps compiling after the repair. Consistency of the repaired family is a paper-level model (second quantisation of (u(a,A)h)(p) = e^{+2πi⟨a,ι(p)⟩}h(φ_Λ p)), not kernel-checked. Gap note: under Mathlib's 2π normalisation the sharp one-particle gap is 2πm; hasMassGap m stays true, not sharp."
}
```

If the registry schema must stay strict (real axiom names only), leave the registry
untouched instead. The record module, this file and the journal then carry the history.

## 5. Measured `#print axioms` closures

They were measured against the current oleans, with FockSpace from BEFORE the in-flight
`bosonGramPerm_cons_laplace` retirement. "k3" = `[propext, Classical.choice, Quot.sound]`.
"B" = `bosonGramPerm_cons_laplace`. "FS15" = the 15 free-scalar private axioms.

| declaration | before (pristine) | after (patched) |
|---|---|---|
| `massShellRestrictionFn_continuous` / `massShellRestrictionSchwartz_eq` / `massShellRestrictionFn_memLp` | k3 | k3 |
| `massShellRestriction_nonzero` | k3 | k3 |
| `segalFieldFn_vacuum`, `segalFieldFn_map_add` | k3 + B | k3 + B |
| `freeScalarField`, `freeScalarField_isWightman`, `freeScalarField_massGap`, `freeScalarField_twoPoint` | k3 + B + FS15 (19) | k3 + B + FS15 (19) |
| `freeScalarField_fieldMap_map_add_yields_false`, `freeScalarField_fieldMap_map_smul_axiom` | k3 + B | k3 + B |
| NEW `poincareActTestFn_timeTranslation_apply`, `inner_timeTranslation_massShellEmbed`, `massShellRestrictionFn_timeTranslation` | — | k3 |

`closures_before.txt` and `closures_after.txt` differ ONLY by the three new lines.

Record module (`closures_record.txt`, compiled against the patched copy):

| declaration | closure |
|---|---|
| `pre_s919_free_scalar_axioms_inconsistent` | k3 + B (no free-scalar axiom; hypothesis form) |
| `stone_oneParticle`, `repaired_oneParticle_energy_ge`, `repaired_oneParticle_energy_pos` | k3 + B |
| `L2_quot_tendsto`, `fwdShellFn_timeShift`, `massShellRestrictionFn_not_forwardPhase`, `fwdShellFn_eq_conj`, `re_inner_K_*`, `fwdShellL2_nonzero` | k3 (in-file `assert_pure_kernel` guards pass) |

Freeze check against the pre-s919 tree (`closures_freeze.txt`):
`pre_s919_library_axioms_derive_false` = k3 + B + the 8 axioms used: poincareRep,
energyMomentumOp, momentum_selfAdjoint, jointSpectralMeasure, vacuum_invariant, covariance,
translations_generated, spectralCondition. `pre_s919_freeScalarField_derives_false` = k3 + B
+ FS15. The three `rfl` checks `@fwdShellFn = @massShellRestrictionFn`,
`@fwdShellL2 = @massShellRestriction` and `@fwdSegalFieldFn = @segalFieldFn` pass.

Downstream consumers outside ScalarField were not re-measured, because patch mode allows no
tree build. These are `OS_reconstruction_unconditional` (Reconstruction.lean:~1552),
`hydrogen_hamiltonian_selfadjoint_unconditional` (SchrodingerEquation.lean:~449) and
`free_scalar_has_mass_gap` (YangMillsMassGap.lean:835). Their axiom NAME sets cannot change,
since the patch adds and removes no axiom. What changes is that, as far as the kernel shows,
the family they rest on is no longer jointly inconsistent. The landing workflow's
`ConsumerClosures.lean` census can be re-run after integration.

## 6. Evidence that the refutation no longer goes through

- `RefutationReplay.lean` puts SpectralSign.lean's argument on top of the patched copy.
  Exactly one error: `massShellRestrictionFn_timeShift`, the `exp(-2πitω)` lemma, fails at
  `rw [SchwartzMap.fourier_coe]` because the definition is now `𝓕⁻`. `sorryAx` then
  propagates to `L2_quot_tendsto`, `free_scalar_spectral_sign_inconsistent`,
  `free_scalar_axioms_derive_false` and `freeScalarField_wightman_derives_false`. Every
  other lemma (Fock isometry, `re_inner_K_neg`, `re_offDiag_id_nonneg`) still compiles.
- The failing step is FALSE after the repair, not just unproved:
  `FreeScalarSignDefect.massShellRestrictionFn_not_forwardPhase` (pure kernel) refutes the
  forward phase law for the library restriction (at `t = 1/(4ω_p)`: `I·f̃ = -I·f̃`).
- The fixed lemma is in the patch: `massShellRestrictionFn_timeTranslation` gives
  `exp(+2πitω_p)`, pure kernel.
- The sign flips through the whole derivation. The record proves the analytic core once for
  a general phase sign `σ` (`L2_quot_tendsto`, `stone_oneParticle`,
  `re_inner_K_le_of_nonpos` / `re_inner_K_ge_of_nonneg`). With the repaired library,
  `repaired_oneParticle_energy_ge` gives `Re⟨P₀ψ,ψ⟩ ≥ 2πm‖f̃‖² > 0`, which the spectral
  condition permits.
- NOT shown in the kernel: consistency of the repaired family. A paper-level model exists:
  `Γ(u)` with `(u(a,A)h)(p) = e^{+2πi⟨a,ι(p)⟩} h(φ_Λ(p))`, `ι(φ_Λ p) = Λᵀι(p)`; `Λᵀ = ηΛ⁻¹η`
  lies in SO⁺(1,3) and preserves the shell and dΩ. It is a homomorphism because
  `poincareActTestFn` is a left action, and its joint translation spectrum is
  `{2π(ω_p, p)}` sums, inside V₊.

## 7. Record-module design (frozen record)

`ScalarFieldSignDefect.lean`:
- §0–§6 depend only on public infrastructure that the repair leaves unchanged:
  `massShellEmbed` and its temperate-growth and polynomial-bound lemmas,
  `toComplexSchwartz`, `OneParticleSpace`, `ScalarFockSpace`, `scalarFPDomain`, FockSpace,
  WightmanAxioms and BorelSpectralMeasure. They also use the two helper lemmas the patch
  ADDS (`poincareActTestFn_timeTranslation_apply`, `inner_timeTranslation_massShellEmbed`).
  `FreezeCheck.lean` shims those two verbatim from the patch to compile §0–§6 against the
  real pre-s919 module. Private names are inaccessible there, so §0–§6 use no ScalarField
  private.
- §6 states the record over the frozen `fwdSegalFieldFn`. It mentions no library axiom and
  no repaired definition, so it survives the repair and any later deletion of the axioms.
- §7 (`massShellRestriction_eq_schwartzL2`, `massShellRestrictionSchwartz_timeShift`,
  `massShellRestrictionFn_not_forwardPhase`, `fwdShellFn_eq_conj`,
  `repaired_oneParticle_energy_ge/_pos`) needs the repaired library. It uses only public
  names: `massShellRestriction`, `massShellRestrictionSchwartz(_eq)`,
  `massShellRestrictionFn(_memLp, _timeTranslation)`, `massShellRestriction_nonzero`,
  `segalFieldFn(_vacuum)`, `onShellEnergy_pos`. If the sign is ever reverted, §7 stops
  compiling. That is the intended tripwire.
- Limitation: the record was not compiled as a standalone module against a BUILT patched
  olean. `lake env` appends a pre-set `LEAN_PATH` after the tree's build dir, so an overlay
  cannot shadow ScalarField through `probe.sh`. The integrated `lake build` is the final
  check.
- **Supersedes** `META/s919-scope/landing/freescalar-refute/ScalarFieldSignDefect.lean`.
  That draft uses the same namespace and overlapping names (`oneP`, `rMul`, `Qm`,
  `timeShift`, ...) and is designed to break after the repair. Land only one, and only this
  one once the patch lands.

## 8. Stale prose

Inside ScalarField.lean, deliberately NOT changed by the patch (dashboard metadata and
pre-existing staleness; owner or orchestrator call):
- ScalarField.lean:9 (`relevance:` dashboard field) "Its mass gap is exactly m (the particle
  mass)". This is true in physicist's units. The formal gap after the repair is 2πm.
- ScalarField.lean:63–64 "`freeScalarField_massGap` : the mass gap equals m (sorry'd)" and
  "`freeScalarField_twoPoint` … (sorry'd)". Pre-existing and stale: both are sorry-free
  (massGap is conditional-form).
- ScalarField.lean:229 and :238 (NARRATIVE) "mass gap equal to the particle mass m" and
  "The two open sorries are freeScalarField_massGap and freeScalarField_twoPoint". The
  second is pre-existing and stale.

Outside my files:
- PhysProof/Targets/YangMillsMassGap.lean:832–834 (`free_scalar_has_mass_gap` docstring) and
  :101 (module list "free field mass gap (sanity check)"). Not wrong. Optionally add "(gap
  2πm in the 2π-normalised convention; `hasMassGap m` holds but is not sharp)".
- PhysProof/Axioms/MathLibDebt.lean:873, :898–899, :944, :950–951 (see §3).
- META/s919-scope/axiom-sweep/free-scalar/NOTES.md and DIGEST.md say "the free-scalar axiom
  family is jointly INCONSISTENT". This becomes historical after the repair and should be
  read as "pre-s919".
- No mentions of the restriction convention were found in docs/*.md or root *.md (grep for
  `massShellRestriction`, "forward shell", "Fourier transform of f restricted").
