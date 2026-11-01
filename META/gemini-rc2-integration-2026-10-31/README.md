# Lean 4.36.0-rc2 Integration Record (`f3f5a99fc4a8668c28effdeffdadf22759811178`)

- **Task:** `gemini-rc2-integration-2026-10-31`
- **Owner:** Gemini 4 Argon (Named Integrator for RC2 landing)
- **Worktree / Branch:** `/home/mischa/projects/PhysProof/.worktrees/gemini-rc2-integration-2026-10-31` (`gemini/rc2-integration-2026-10-31`)
- **Canonical Landing Commit on `main` & `origin/main`:** `f3f5a99fc4a8668c28effdeffdadf22759811178` (`tree: edbf8f09eed90f5ca2444a98a590c32ec609d624`, GPG-signed)
- **Post-Prep Compatibility Repair Commit:** `55734a6fe9f9d16ed8d85b502b2a2d94324514bb` (`tree: ca74e1619f48c3afe56ee82cd6c63c3f03bc437c`)
- **Combined Candidate Commit:** `5e7c67167a61727672769450a47ab2e5d3c5a7e9`
- **Previous `main` Commit:** `52e2b95502ea4ed8d87783169da5fb2cf707469a`
- **Toolchain:** `leanprover/lean4:v4.36.0-rc2`
- **Pinned Dependencies:** `mathlib` `9d581dfff2e41de989072ea63abf3daf69311520` (`v4.36.0-rc2`), `QuantumInfo` `9eed7dc0387f29f24f6f746163d4d9613de0c680`, `proofwidgets` `16259c0d07d61ee37d999d05b5cf96338b8daa11`

---

## 1. What Was Merged and in Which Order

| Step | Task ID | Commit SHA | Git `%P` Parent(s) | Logical Predecessor(s) | Scope / Role |
|---|---|---|---|---|---|
| 1 | `lean436-rc2-prep-2026-10-29` | `1e3df27e6fdc73faf0fde2af433aef6eec8e61ab` | `c179f5b36eab` | `52e2b95502ea` | Codex RC2 preparation base (Lean v4.36.0-rc2 + Mathlib 9d581dfff2e41de989072ea63abf3daf69311520 + 86 Oct-23/24/29 migration tasks) |
| 2 | `lean436-rc2-candidate-2026-10-30` | `1f5cd4b37190a7696ff7f14e2a3adc7d012343c5` | `52e2b95502ea`, `1e3df27e6fdc` | `1e3df27e6fdc` | Codex RC2 candidate assembly |
| 3 | `lean436-poisson-spatial-2026-10-30` | `2a67d84f9874636626da22555a56b3fd0c66b6b8` | `1f5cd4b37190` | `1f5cd4b37190` | Gemini PoissonSpatial Batch 1 (4 modules: PoissonSpatialPointProcess, PoissonSpatialCylinder, PoissonSpatialCampbell, PoissonSpatialFactorialMoment) |
| 4 | `lean436-poisson-spatial-batch2-2026-10-30` | `c668fe113b93ca5e9ce76af4242cb8f53d91c8b0` | `2a67d84f9874` | `2a67d84f9874` | Gemini PoissonSpatial Batch 2 (3 modules: PoissonSpatialLaplace, PoissonSpatialNoncollision, PoissonSpatialRestriction) |
| 5 | `lean436-poisson-minkowski-a-2026-10-30` | `0da505e79193dd3a693e5d454d2080204c23aebd` | `c668fe113b93` | `c668fe113b93` | Gemini PoissonMinkowski Batch A (2 modules: PoissonMinkowskiPointProcess, PoissonMinkowskiSprinkling) |
| 6 | `lean436-poisson-minkowski-b-2026-10-30` | `91c202987c163c8a63edfa59a3cf72d857988dc8` | `0da505e79193` | `0da505e79193` | Gemini PoissonMinkowski Batch B (7 modules: SprinklingExpectedCountBoundary, MyrheimMeyerTwoDimensional, MyrheimMeyerIntervalVolume, PoissonMinkowskiFirstMoment, PoissonMinkowskiInfiniteRegion, MyrheimMeyerPoissonConsistency, MyrheimMeyerStrongLaw) |
| 7 | `claude-e8-rc2-batch1-2026-10-30` | `b8939d0e90247e1d63c2680bda0bcfbd3f516402` | `f22ea7c931b7` | `1f5cd4b37190` | Claude E8 Batch 1 (4 modules: E8CartanGeometry, E8SimpleRootGeometry, E8RootReflection, E8ChevalleyBasis) |
| 8 | `claude-e8-rc2-batch2-2026-10-30` | `1ad5c77920b4a517bb95e94da48ddc45b6dca60f` | `39c818b937af` | `b8939d0e9024` | Claude E8 Batch 2 (5 modules: E8GeckGenerators, E8GeckRelations, E8GeckSerre, E8GeckDerivation, E8GeckAdjoint) |
| 9 | `claude-e8-rc2-batch3-2026-10-30` | `93fba10b48b90c2e6bb7287fd7e289402e92ee6e` | `cb3714d1c6d0` | `1ad5c77920b4` | Claude E8 Batch 3 (7 modules: E8KillingForm, E8CompactForm, E8GeckCompactGroup, E8GeckCompactManifold, E8GeckCompactTorus, E8GeckCompactRootDecomposition, E8GeckCompactSimple) |
| 10 | `lean436-rc2-combined-candidate-2026-10-30` | `5e7c67167a61727672769450a47ab2e5d3c5a7e9` | `91c202987c16`, `93fba10b48b9` | `91c202987c16`, `93fba10b48b9` | Gemini combined merge of Poisson/Minkowski chain (91c202987c16) and Claude E8 chain (93fba10b48b9); initial full build exposed the 13 failing post-prep modules |
| 11 | `lean436-post-prep-compat-2026-10-30 / lean436-post-prep-compat-downstream-2026-10-30` | `55734a6fe9f9d16ed8d85b502b2a2d94324514bb` | `5e7c67167a61` | `5e7c67167a61` | Gemini repair of the 13 failing modules from 5e7c67167a61 plus 57 unblocked downstream modules (70 .lean files total); full 20,407-job RC2 build passed with 0 errors |
| 12 | `lean436-post-prep-compat-2026-10-30 (canonical landing commit)` | `f3f5a99fc4a8668c28effdeffdadf22759811178` | `55734a6fe9f9` | `55734a6fe9f9` | Gemini metadata follow-up recording authoritative dependency SHAs, Mathlib 9d581dfff2e4, and qualified RC2 compatibility scope; fast-forwarded onto main and origin/main |

---

## 2. The 13-Module Fix in `55734a6fe9f9d16ed8d85b502b2a2d94324514bb` (Before/After Error Text)

When `LAKE_NO_EMIT=1 bash scripts/lake-build.sh` was run on the combined RC2 candidate `5e7c67167a61727672769450a47ab2e5d3c5a7e9` (log SHA-256 `cb891290ac0ff51ac6755b506e6c786ff4adcbec0f475adf62e71f99e46784a1`), **13 modules failed directly**, blocking **57 downstream modules** (`70` modified `.lean` files total in `55734a6fe9f9d16ed8d85b502b2a2d94324514bb`).

After applying the fixes in `55734a6fe9f9d16ed8d85b502b2a2d94324514bb`, the full repository build (`20,407` jobs, `34,620` declarations + `27,855` auto-generated declarations across 6 linters) completed with **`0` errors** (retained log `META/lean436-post-prep-compat-2026-10-30/build-full-rc2-passed.log`, SHA-256 `d5dbcd3555099891640aaaa734feefde873eca45be9475aabdbe5aa82ec32f1b`).

### 2.1. `PhysProof/Algebra/LieGroup/EuclideanSpinConjugation.lean`

**Before (`5e7c67167a61` build error text):**
```text
error: PhysProof/Algebra/LieGroup/EuclideanSpinConjugation.lean:53:2: Type mismatch: After simplification, term
  h
 has type
  @Membership.mem (CliffordAlgebra (quadraticForm n)) (Submodule ℝ (CliffordAlgebra (quadraticForm n)))
    SetLike.instMembership (ι (quadraticForm n)).range
    (↑(spinGroup.toUnits g) * (ι (quadraticForm n)) v * ↑(spinGroup.toUnits g)⁻¹)
but is expected to have type
  @Membership.mem (Clifford n) (Submodule ℝ (CliffordAlgebra (quadraticForm n))) SetLike.instMembership
    (ι (quadraticForm n)).range ((cliffordConjugation g) ((ι (quadraticForm n)) v))
```

**After (`55734a6fe9f9` build output):**
```text
⚠ [4775/5413] Replayed PhysProof.Algebra.LieGroup.EuclideanSpinConjugation
-- 0 errors
```

**Fix diff (`5e7c67167a61..55734a6fe9f9`):**
```diff
diff --git a/PhysProof/Algebra/LieGroup/EuclideanSpinConjugation.lean b/PhysProof/Algebra/LieGroup/EuclideanSpinConjugation.lean
index b01247f9a..9e3be51f4 100644
--- a/PhysProof/Algebra/LieGroup/EuclideanSpinConjugation.lean
+++ b/PhysProof/Algebra/LieGroup/EuclideanSpinConjugation.lean
@@ -50,7 +50,8 @@ theorem cliffordConjugation_iota_mem {n : ℕ} (g : Spin n) (v : Fin n → ℝ)
       LinearMap.range (ι (quadraticForm n)) := by
   have h := spinGroup.conjAct_smul_ι_mem_range_ι
     (x := spinGroup.toUnits g) g.property v
-  simpa only [ConjAct.units_smul_def, ConjAct.ofConjAct_toConjAct] using h
+  rw [ConjAct.units_smul_def, ConjAct.ofConjAct_toConjAct] at h
+  exact h
 
 /-- Restriction of actual conjugation to the embedded vector space. -/
 def vectorActionLinear {n : ℕ} (g : Spin n) : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ) :=
```

### 2.2. `PhysProof/Algebra/LieGroup/OctonionQuaternionStabilizer.lean`

**Before (`5e7c67167a61` build error text):**
```text
error: PhysProof/Algebra/LieGroup/OctonionQuaternionStabilizer.lean:227:2: Tactic `apply` failed: could not unify the conclusion of `isPathConnected_iff_pathConnectedSpace.mp`
  PathConnectedSpace ↑?m.5
with the goal
  PathConnectedSpace UnitQuaternion

Note: The full type of `isPathConnected_iff_pathConnectedSpace.mp` is
  IsPathConnected ?m.5 → PathConnectedSpace ↑?m.5

⊢ PathConnectedSpace UnitQuaternion
```

**After (`55734a6fe9f9` build output):**
```text
⚠ [18622/19267] Replayed PhysProof.Algebra.LieGroup.OctonionQuaternionStabilizer
-- 0 errors
```

**Fix diff (`5e7c67167a61..55734a6fe9f9`):**
```diff
diff --git a/PhysProof/Algebra/LieGroup/OctonionQuaternionStabilizer.lean b/PhysProof/Algebra/LieGroup/OctonionQuaternionStabilizer.lean
index ad1643387..473e574af 100644
--- a/PhysProof/Algebra/LieGroup/OctonionQuaternionStabilizer.lean
+++ b/PhysProof/Algebra/LieGroup/OctonionQuaternionStabilizer.lean
@@ -224,8 +224,7 @@ theorem unitQuaternion_set_eq_sphere :
 
 /-- Unit real quaternions form a three-sphere and are path connected. -/
 instance instPathConnectedSpaceUnitQuaternion : PathConnectedSpace UnitQuaternion := by
-  apply isPathConnected_iff_pathConnectedSpace.mp
-  change IsPathConnected {q : Quaternion ℝ | Quaternion.normSq q = 1}
+  apply isPathConnected_iff_pathConnectedSpace (F := {q : Quaternion ℝ | Quaternion.normSq q = 1}).mp
   rw [unitQuaternion_set_eq_sphere]
   apply isPathConnected_sphere ?_ 0 (by norm_num)
   rw [← Module.finrank_eq_rank, Quaternion.finrank_eq_four]
```

### 2.3. `PhysProof/Analysis/SpectralTheory/BorelPVM4FunctionalCalculus.lean`

**Before (`5e7c67167a61` build error text):**
```text
error: PhysProof/Analysis/SpectralTheory/BorelPVM4FunctionalCalculus.lean:26:26: Type mismatch
  E.proj_inter ?m.80 ?m.81 ?m.82 ?m.83
has type
  @OrthogonalProjection.toClm H inst✝² inst✝¹ inst✝ (E.proj (?m.80 ∩ ?m.81) ⋯) =
    (E.proj ?m.80 ?m.82).toClm ∘SL (E.proj ?m.81 ?m.83).toClm
but is expected to have type
  @OrthogonalProjection.toClm H inst✝² inst✝¹ inst✝ (E.proj (f ⁻¹' (S ∩ T)) ⋯) =
    (E.proj (f ⁻¹' S) ⋯).toClm ∘SL (E.proj (f ⁻¹' T) ⋯).toClm
error: PhysProof/Analysis/SpectralTheory/BorelPVM4FunctionalCalculus.lean:65:2: 'change' tactic failed, pattern
  ENNReal.ofReal (‖(E.proj ?m.93 ?m.94).toClm v‖ ^ 2) = ?m.107
is not definitionally equal to target
  ENNReal.ofReal (‖(E.encoded.proj (decode ⁻¹' S) ⋯).toClm v‖ ^ 2) = ENNReal.ofReal (‖(E.proj S hS).toClm v‖ ^ 2)
error: PhysProof/Analysis/SpectralTheory/BorelPVM4FunctionalCalculus.lean:134:2: 'change' tactic failed, pattern
  (E.proj ?m.136 ?m.137).toClm = ?m.143
is not definitionally equal to target
  (E.encoded.proj (decode ⁻¹' S) ⋯).toClm = (E.proj S hS).toClm
error: PhysProof/Analysis/SpectralTheory/BorelPVM4FunctionalCalculus.lean:169:93: unsolved goals
H : Type u_1
inst✝² : NormedAddCommGroup H
inst✝¹ : InnerProductSpace ℂ H
inst✝ : CompleteSpace H
E : BorelPVM4 H
f : (Fin 4 → ℝ) → ℝ
hf : Measurable f
v : H
S : Set ℝ
hS : MeasurableSet S
⊢ ENNReal.ofReal (‖((sorry E f hf).proj S hS).toClm v‖ * ‖((sorry E f hf).proj S hS).toClm v‖) =
    ENNReal.ofReal (‖(E.proj (f ⁻¹' S) ⋯).toClm v‖ * ‖(E.proj (f ⁻¹' S) ⋯).toClm v‖)
error: PhysProof/Analysis/SpectralTheory/BorelPVM4FunctionalCalculus.lean:196:2: Type mismatch
  boundedOp_pushforward E (fun q ↦ q i) (measurable_pi_apply i) f hf hb
has type
  E.boundedOp (f ∘ fun q ↦ q i) ⋯ ⋯ = (E.pushforward (fun q ↦ q i) ⋯).offDiagOpB f hf hb
but is expected to have type
  E.boundedOp (fun q ↦ f (q i)) ⋯ ⋯ = (E.marginalPVMB i).offDiagOpB f hf hb
```

**After (`55734a6fe9f9` build output):**
```text
⚠ [18444/19267] Replayed PhysProof.Analysis.SpectralTheory.BorelPVM4FunctionalCalculus
-- 0 errors
```

**Fix diff (`5e7c67167a61..55734a6fe9f9`):**
```diff
diff --git a/PhysProof/Analysis/SpectralTheory/BorelPVM4FunctionalCalculus.lean b/PhysProof/Analysis/SpectralTheory/BorelPVM4FunctionalCalculus.lean
index 8a61dfaf6..fbb66d4ea 100644
--- a/PhysProof/Analysis/SpectralTheory/BorelPVM4FunctionalCalculus.lean
+++ b/PhysProof/Analysis/SpectralTheory/BorelPVM4FunctionalCalculus.lean
@@ -23,7 +23,7 @@ def pushforward (E : BorelPVM4 H) (f : (Fin 4 → ℝ) → ℝ) (hf : Measurable
   proj S hS := E.proj (f ⁻¹' S) (hS.preimage hf)
   proj_empty := (E.proj_congr preimage_empty _ _).trans E.proj_empty
   proj_univ := (E.proj_congr preimage_univ _ _).trans E.proj_univ
-  proj_inter S T hS hT := E.proj_inter _ _ _ _
+  proj_inter S T hS hT := E.proj_inter (f ⁻¹' S) (f ⁻¹' T) (hS.preimage hf) (hT.preimage hf)
   proj_iUnion_disjoint s hs hd v := by
     have h := E.proj_iUnion_disjoint (fun i => f ⁻¹' s i)
       (fun i => (hs i).preimage hf) (fun i j hij => (hd hij).preimage f) v
```

### 2.4. `PhysProof/Physics/GUT/GUTEmbeddingKernelBoundary.lean`

**Before (`5e7c67167a61` build error text):**
```text
error: PhysProof/Physics/GUT/GUTEmbeddingKernelBoundary.lean:80:2: unsolved goals
case refine_2.«0».«0»
hn : phase ^ (-3) = 1
⊢ phase ^ 3 = 1
```

**After (`55734a6fe9f9` build output):**
```text
⚠ [19751/20407] Replayed PhysProof.Physics.GUT.GUTEmbeddingKernelBoundary
-- 0 errors
```

**Fix diff (`5e7c67167a61..55734a6fe9f9`):**
```diff
diff --git a/PhysProof/Physics/GUT/GUTEmbeddingKernelBoundary.lean b/PhysProof/Physics/GUT/GUTEmbeddingKernelBoundary.lean
index ac17ad089..2640a5da1 100644
--- a/PhysProof/Physics/GUT/GUTEmbeddingKernelBoundary.lean
+++ b/PhysProof/Physics/GUT/GUTEmbeddingKernelBoundary.lean
@@ -82,7 +82,7 @@ theorem mismatch_maps_to_one_PS : inclSM_PS kernelMismatch = 1 := by
       (1 : Matrix (Fin 2) (Fin 2) ℂ)
     have hn : phase ^ (-3 : ℤ) = 1 := by rw [zpow_neg, phase_zpow_three, inv_one]
     ext i j
-    fin_cases i <;> fin_cases j <;> simp [phase_zpow_three, hn, Matrix.diagonal]
+    fin_cases i <;> fin_cases j <;> simp [phase_cube, phase_zpow_three, hn, Matrix.diagonal]
 
 /-- Exact SU(5) image: a nonidentity scalar color block and the identity weak block. -/
 theorem mismatch_SU5_matrix : (inclSM kernelMismatch).val =
```

### 2.5. `PhysProof/Physics/QFT/FreeField/SegalFieldBounds.lean`

**Before (`5e7c67167a61` build error text):**
```text
error: PhysProof/Physics/QFT/FreeField/SegalFieldBounds.lean:96:2: Type mismatch: After simplification, term
  lp.norm_rpow_eq_tsum
    (of_eq_true
      (Eq.trans (Eq.trans (congrArg (LT.lt 0) (ENNReal.toReal_ofNat 2)) Nat.ofNat_pos._simp_1) (eq_true True.intro)))
    Ψ
 has type
  @Eq ℝ (‖Ψ‖ ^ 2) (∑' (i : ℕ), ‖↑Ψ i‖ ^ 2)
but is expected to have type
  @Eq ℝ (‖Ψ‖ ^ 2) (∑' (n : ℕ), ‖↑Ψ n‖ ^ 2)
```

**After (`55734a6fe9f9` build output):**
```text
⚠ [19477/20407] Replayed PhysProof.Physics.QFT.FreeField.SegalFieldBounds
-- 0 errors
```

**Fix diff (`5e7c67167a61..55734a6fe9f9`):**
```diff
diff --git a/PhysProof/Physics/QFT/FreeField/SegalFieldBounds.lean b/PhysProof/Physics/QFT/FreeField/SegalFieldBounds.lean
index 68bc1d200..488ae63e9 100644
--- a/PhysProof/Physics/QFT/FreeField/SegalFieldBounds.lean
+++ b/PhysProof/Physics/QFT/FreeField/SegalFieldBounds.lean
@@ -93,8 +93,9 @@ theorem annihilationH_norm_le (f : h) (n : ℕ) (y : BosonNParticleSpace h (n +
 /-- The actual Fock norm is the square sum of the sector norms. -/
 theorem norm_sq_eq_tsum_sector (Ψ : BoseFockSpace h) :
     ‖Ψ‖ ^ 2 = ∑' n, ‖Ψ.1 n‖ ^ 2 := by
-  simpa only [ENNReal.toReal_ofNat, Real.rpow_two] using
-    lp.norm_rpow_eq_tsum (by norm_num : 0 < (2 : ENNReal).toReal) Ψ
+  have H := lp.norm_rpow_eq_tsum (by norm_num : 0 < (2 : ENNReal).toReal) Ψ
+  simp only [ENNReal.toReal_ofNat, Real.rpow_two] at H
+  exact H
 
 /-- Sector squared norms are summable for every actual Fock vector. -/
 theorem summable_norm_sq_sector (Ψ : BoseFockSpace h) :
```

### 2.6. `PhysProof/Physics/QFT/FreeField/MassShellConjugation.lean`

**Before (`5e7c67167a61` build error text):**
```text
error: PhysProof/Physics/QFT/FreeField/MassShellConjugation.lean:52:6: Tactic `rewrite` failed: Did not find an occurrence of the pattern
  inner ?m.29 ?f ?g
in the target expression
  inner ℂ ((conjugate m hm) u) ((conjugate m hm) v) = inner ℂ v u

m : ℝ
hm : 0 < m
u v : OneParticleSpace m hm
⊢ inner ℂ ((conjugate m hm) u) ((conjugate m hm) v) = inner ℂ v u

Note: The target expression is not type-correct under the `implicit` transparency level, which may have triggered the failure. This is usually caused by unfolding of semireducible definitions in prior tactic steps. Use `set_option linter.tacticCheckInstances true` to investigate the source of the issue.
Full error:
  Application type mismatch: The argument
    (conjugate m hm) u
  has type
    OneParticleSpace m hm
  but is expected to have type
    ↥(Lp ℂ 2 (massShellMeasure m hm))
```

**After (`55734a6fe9f9` build output):**
```text
⚠ [19549/20407] Replayed PhysProof.Physics.QFT.FreeField.MassShellConjugation
-- 0 errors
```

**Fix diff (`5e7c67167a61..55734a6fe9f9`):**
```diff
diff --git a/PhysProof/Physics/QFT/FreeField/MassShellConjugation.lean b/PhysProof/Physics/QFT/FreeField/MassShellConjugation.lean
index 17f48310a..8bde02850 100644
--- a/PhysProof/Physics/QFT/FreeField/MassShellConjugation.lean
+++ b/PhysProof/Physics/QFT/FreeField/MassShellConjugation.lean
@@ -47,12 +47,15 @@ theorem conjugate_eq_star (m : ℝ) (hm : 0 < m) (u : OneParticleSpace m hm) :
 theorem conjugate_inner (m : ℝ) (hm : 0 < m) (u v : OneParticleSpace m hm) :
     @inner ℂ (OneParticleSpace m hm) _ (conjugate m hm u) (conjugate m hm v) =
       @inner ℂ (OneParticleSpace m hm) _ v u := by
-  change @inner ℂ (Lp ℂ 2 (massShellMeasure m hm)) _ _ _ =
-    @inner ℂ (Lp ℂ 2 (massShellMeasure m hm)) _ v u
+  let u' : Lp ℂ 2 (massShellMeasure m hm) := conjugate m hm u
+  let v' : Lp ℂ 2 (massShellMeasure m hm) := conjugate m hm v
+  let u0 : Lp ℂ 2 (massShellMeasure m hm) := u
+  let v0 : Lp ℂ 2 (massShellMeasure m hm) := v
+  change inner ℂ u' v' = inner ℂ v0 u0
   rw [L2.inner_def, L2.inner_def]
   apply integral_congr_ae
   filter_upwards [conjugate_coeFn m hm u, conjugate_coeFn m hm v] with p hu hv
-  simp [hu, hv, RCLike.inner_apply, mul_comm]
+  simp [u', v', u0, v0, hu, hv, RCLike.inner_apply, mul_comm]
 
 @[simp] theorem conjugate_conjugate (m : ℝ) (hm : 0 < m) (u : OneParticleSpace m hm) :
     conjugate m hm (conjugate m hm u) = u := by
```

### 2.7. `PhysProof/Physics/QFT/FreeField/PauliJordanInitialData.lean`

**Before (`5e7c67167a61` build error text):**
```text
error: PhysProof/Physics/QFT/FreeField/PauliJordanInitialData.lean:104:6: Tactic `rewrite` failed: Did not find an occurrence of the pattern
  ∫ (x : EuclideanSpace ℝ (Fin 3)),
    ?g
      x ∂Measure.withDensity ?m.41 fun x ↦ ENNReal.ofReal (((fun x ↦ ?m.52) / ((fun x ↦ ?m.65) * onShellEnergy m hm)) x)
in the target expression
  (∫ (p : EuclideanSpace ℝ (Fin 3)), g p ∂volume.withDensity fun p ↦ ENNReal.ofReal (1 / (2 * onShellEnergy m hm p))) =
    ∫ (p : EuclideanSpace ℝ (Fin 3)), (1 / (2 * onShellEnergy m hm p)) • g p

m : ℝ
hm : 0 < m
g : Momentum → ℂ
⊢ (∫ (p : EuclideanSpace ℝ (Fin 3)), g p ∂volume.withDensity fun p ↦ ENNReal.ofReal (1 / (2 * onShellEnergy m hm p))) =
    ∫ (p : EuclideanSpace ℝ (Fin 3)), (1 / (2 * onShellEnergy m hm p)) • g p
error: PhysProof/Physics/QFT/FreeField/PauliJordanInitialData.lean:137:2: Type mismatch: After simplification, term
  hi
 has type
  @Eq ℂ (∫ (v : Momentum), (𝓕⁻ ((SchwartzMap.postcompCLM Complex.ofRealCLM) h)) v) ↑(h 0)
but is expected to have type
  @Eq ℂ (∫ (p : Momentum), (spatialInverseFourier h) p) ↑(h 0)
error: PhysProof/Physics/QFT/FreeField/PauliJordanInitialData.lean:186:66: unsolved goals
case e'_8
m : ℝ
hm : 0 < m
g : SchwartzMap Momentum ℂ
t : ℝ
p : Momentum
hd :
  HasDerivAt (fun x ↦ Complex.exp (↑(2 * Real.pi * id x * onShellEnergy m hm p) * Complex.I))
    (Complex.exp (↑(2 * Real.pi * id t * onShellEnergy m hm p) * Complex.I) *
      (↑(2 * Real.pi * 1 * onShellEnergy m hm p) * Complex.I))
    t
hd' :
  HasDerivAt
    (fun y ↦
      ↑(1 / (2 * onShellEnergy m hm p)) *
        (Complex.exp (↑(2 * Real.pi * id y * onShellEnergy m hm p) * Complex.I) * g p))
    (↑(1 / (2 * onShellEnergy m hm p)) *
```

**After (`55734a6fe9f9` build output):**
```text
⚠ [19529/20407] Replayed PhysProof.Physics.QFT.FreeField.PauliJordanInitialData
-- 0 errors
```

**Fix diff (`5e7c67167a61..55734a6fe9f9`):**
```diff
diff --git a/PhysProof/Physics/QFT/FreeField/PauliJordanInitialData.lean b/PhysProof/Physics/QFT/FreeField/PauliJordanInitialData.lean
index 18cb30e87..9a1061981 100644
--- a/PhysProof/Physics/QFT/FreeField/PauliJordanInitialData.lean
+++ b/PhysProof/Physics/QFT/FreeField/PauliJordanInitialData.lean
@@ -101,14 +101,14 @@ theorem integral_massShell_eq_density (m : ℝ) (hm : 0 < m) (g : Momentum → 
     (∫ p, g p ∂massShellMeasure m hm) =
       ∫ p, (1 / (2 * onShellEnergy m hm p) : ℝ) • g p := by
   unfold massShellMeasure
-  rw [integral_withDensity_eq_integral_toReal_smul
-    (Measurable.ennreal_ofReal (measurable_const.div
-      (measurable_const.mul (onShellEnergy_contDiff m hm).continuous.measurable)))
+  have hm_meas : Measurable (fun p => ENNReal.ofReal (1 / (2 * onShellEnergy m hm p))) :=
+    Measurable.ennreal_ofReal (measurable_const.div
+      (measurable_const.mul (onShellEnergy_contDiff m hm).continuous.measurable))
+  rw [integral_withDensity_eq_integral_toReal_smul hm_meas
     (Filter.Eventually.of_forall fun _ => ENNReal.ofReal_lt_top)]
   congr 1
   ext p
   rw [ENNReal.toReal_ofReal (massShellDensity_pos m hm p).le]
-  rfl
 
 /-- Reality of spatial tests gives conjugate inverse Fourier values at opposite momenta. -/
 theorem spatialInverseFourier_neg (h : SpatialSchwartz) (p : Momentum) :
@@ -134,7 +134,8 @@ theorem integral_spatialInverseFourier (h : SpatialSchwartz) :
   change fourier (fourierInv (SchwartzMap.postcompCLM Complex.ofRealCLM h) :
     SchwartzMap Momentum ℂ) 0 = (h 0 : ℂ) at hi
   rw [SchwartzMap.fourier_coe, Real.fourier_eq] at hi
-  simpa only [inner_zero_right, neg_zero, AddChar.map_zero_eq_one, one_smul] using hi
+  simp only [inner_zero_right, neg_zero, AddChar.map_zero_eq_one, one_smul] at hi
+  exact hi
 
 /-- Zero displacement at time zero, proved by momentum reflection and real tests. -/
 theorem timeKernel_zero (m : ℝ) (hm : 0 < m) : timeKernel m hm 0 = 0 := by
@@ -188,7 +189,7 @@ private theorem hasDerivAt_densityTimeIntegrand (m : ℝ) (hm : 0 < m)
     (onShellEnergy m hm p)).ofReal_comp.mul_const Complex.I).cexp
   have hd' := (hd.mul_const (g p)).const_mul
     ((1 / (2 * onShellEnergy m hm p) : ℝ) : ℂ)
-  convert hd' using 1
+  refine (hd'.congr_of_eventuallyEq (Filter.Eventually.of_forall fun s => rfl)).congr_deriv ?_
   simp only [mul_one, id_eq, timePhase]
   have hw : (onShellEnergy m hm p : ℂ) ≠ 0 :=
     Complex.ofReal_ne_zero.mpr (ne_of_gt (onShellEnergy_pos m hm p))
```

### 2.8. `PhysProof/Validation/Unified.lean`

**Before (`5e7c67167a61` build error text):**
```text
error: PhysProof/Validation/Unified.lean:951:8: Type mismatch: After simplification, term
  HasDerivAt.sub (hasDerivAt_const p 1) (hasDerivAt_id p)
 has type
  @HasDerivAt ℝ DenselyNormedField.toNontriviallyNormedField ℝ Real.normedAddCommGroup.toAddCommGroup
    RCLike.toInnerProductSpaceReal.toModule PseudoMetricSpace.toUniformSpace.toTopologicalSpace ⋯ ((fun x ↦ 1) - id)
    (-1) p
but is expected to have type
  @HasDerivAt ℝ DenselyNormedField.toNontriviallyNormedField ℝ Real.instAddCommGroup Semiring.toModule
    PseudoMetricSpace.toUniformSpace.toTopologicalSpace ⋯ (fun x ↦ 1 - x) (-1) p
error: PhysProof/Validation/Unified.lean:961:10: Tactic `rewrite` failed: Did not find an occurrence of the pattern
  -p * p⁻¹
in the target expression
  binaryShannonEntropy = (fun x ↦ -x * Real.log x) - fun x ↦ (1 - x) * Real.log (1 - x)

case e'_8
hhalf : binaryShannonEntropy (1 / 2) = Real.log 2
p : ℝ
hp0 : 0 < p
hp1 : p < 1
h1p : 0 < 1 - p
hp_ne : p ≠ 0
h1p_ne : 1 - p ≠ 0
hd1 : HasDerivAt (fun x ↦ -x * Real.log x) (-1 * Real.log p + -p * p⁻¹) p
hsub : HasDerivAt (fun x ↦ 1 - x) (-1) p
hd2 : HasDerivAt (fun x ↦ (1 - x) * Real.log (1 - x)) (-1 * Real.log (1 - p) + (1 - p) * ((1 - p)⁻¹ * -1)) p
htot :
  HasDerivAt ((fun x ↦ -x * Real.log x) - fun x ↦ (1 - x) * Real.log (1 - x))
error: PhysProof/Validation/Unified.lean:1117:6: Type mismatch: After simplification, term
  HasDerivAt.sub (hasDerivAt_const θ_C θ_R) (hasDerivAt_id θ_C)
 has type
  @HasDerivAt ℝ DenselyNormedField.toNontriviallyNormedField ℝ Real.normedAddCommGroup.toAddCommGroup
    RCLike.toInnerProductSpaceReal.toModule PseudoMetricSpace.toUniformSpace.toTopologicalSpace ⋯ ((fun x ↦ θ_R) - id)
    (-1) θ_C
but is expected to have type
  @HasDerivAt ℝ DenselyNormedField.toNontriviallyNormedField ℝ Real.instAddCommGroup Semiring.toModule
    PseudoMetricSpace.toUniformSpace.toTopologicalSpace ⋯ (fun x ↦ θ_R - x) (-1) θ_C
error: PhysProof/Validation/Unified.lean:1312:0: unified_validation_with_derived_physics contains sorry
```

**After (`55734a6fe9f9` build output):**
```text
⚠ [20355/20407] Replayed PhysProof.Validation.Unified
-- 0 errors
```

**Fix diff (`5e7c67167a61..55734a6fe9f9`):**
```diff
diff --git a/PhysProof/Validation/Unified.lean b/PhysProof/Validation/Unified.lean
index a3339de9a..375b5727b 100644
--- a/PhysProof/Validation/Unified.lean
+++ b/PhysProof/Validation/Unified.lean
@@ -948,12 +948,17 @@ theorem landauer_shannon_entropy_max_and_universal_scaling_matches_derived :
           ((-1) * Real.log p + (-p) * p⁻¹) p :=
         (hasDerivAt_id p).neg.mul (Real.hasDerivAt_log hp_ne)
       have hsub : HasDerivAt (fun x : ℝ => 1 - x) (-1) p := by
-        simpa using (hasDerivAt_const p (1 : ℝ)).sub (hasDerivAt_id p)
+        have h := (hasDerivAt_const p (1 : ℝ)).sub (hasDerivAt_id p)
+        norm_num at h
+        exact h
       have hd2 : HasDerivAt (fun x : ℝ => (1 - x) * Real.log (1 - x))
           ((-1) * Real.log (1 - p) + (1 - p) * ((1 - p)⁻¹ * (-1))) p :=
         hsub.mul ((Real.hasDerivAt_log h1p_ne).comp p hsub)
-      have htot := hd1.sub hd2
-      convert htot using 1
+      have htot : HasDerivAt binaryShannonEntropy
+          ((-1) * Real.log p + (-p) * p⁻¹ -
+            ((-1) * Real.log (1 - p) + (1 - p) * ((1 - p)⁻¹ * (-1)))) p :=
+        hd1.sub hd2
+      refine htot.congr_deriv ?_
       have hcancel1 : (-p) * p⁻¹ = -1 := by
         rw [neg_mul, mul_inv_cancel₀ hp_ne]
       have hcancel2 : (1 - p) * ((1 - p)⁻¹ * (-1)) = -1 := by
@@ -1114,15 +1119,16 @@ theorem page_wootters_relational_time_calculus_and_stationarity_matches_derived
     refine ⟨?_, pw_time_malus_visibility_matches_derived.1 θ_C⟩
     unfold pw_time_malusProb quantumCorrelation_singlet
     have hsub : HasDerivAt (fun x : ℝ => θ_R - x) (-1) θ_C := by
-      simpa using (hasDerivAt_const θ_C θ_R).sub (hasDerivAt_id θ_C)
+      have h := (hasDerivAt_const θ_C θ_R).sub (hasDerivAt_id θ_C)
+      norm_num at h
+      exact h
     have hcos : HasDerivAt (fun x : ℝ => Real.cos (θ_R - x))
         (-Real.sin (θ_R - θ_C) * (-1)) θ_C := by
       simpa [Function.comp_def] using (Real.hasDerivAt_cos (θ_R - θ_C)).comp θ_C hsub
     have hprob : HasDerivAt (fun x : ℝ => (1 - -Real.cos (θ_R - x)) / 2)
         ((0 - -(-Real.sin (θ_R - θ_C) * (-1))) / 2) θ_C :=
       ((hasDerivAt_const θ_C (1 : ℝ)).sub hcos.neg).div_const 2
-    convert hprob using 1
-    ring
+    exact hprob.congr_deriv (by ring)
   · intro θ_R θ_C
     have hstat := pw_time_internal_stationarity_matches_derived.1 θ_R
     refine ⟨hstat θ_C, ?_⟩
```

### 2.9. `PhysProof/Algebra/LieGroup/SpecialOrthogonalGivensGeneration.lean`

**Before (`5e7c67167a61` build error text):**
```text
error: PhysProof/Algebra/LieGroup/SpecialOrthogonalGivensGeneration.lean:142:26: `simp` made no progress
error: PhysProof/Algebra/LieGroup/SpecialOrthogonalGivensGeneration.lean:150:6: unsolved goals
case refine_2.refine_2
m : ℕ
C : SpecialOrthogonalGroup (m + 1)
hcol : ∀ (i : Fin (m + 1)), ↑C i 0 = if i = 0 then 1 else 0
hrow : ∀ (j : Fin (m + 1)), ↑C 0 j = if j = 0 then 1 else 0
B : Matrix (Fin m) (Fin m) ℝ := fun i j ↦ ↑C i.succ j.succ
hBorth : B * Bᵀ = 1
i j : Fin (m + 1)
i' j' : Fin m
⊢ ↑C i'.succ j'.succ = blockEmbedMatrix (fun i j ↦ ↑C i.succ j.succ) i'.succ j'.succ
error: PhysProof/Algebra/LieGroup/SpecialOrthogonalGivensGeneration.lean:159:6: unsolved goals
case refine_2.refine_2
m : ℕ
C : SpecialOrthogonalGroup (m + 1)
hcol : ∀ (i : Fin (m + 1)), ↑C i 0 = if i = 0 then 1 else 0
hrow : ∀ (j : Fin (m + 1)), ↑C 0 j = if j = 0 then 1 else 0
B : Matrix (Fin m) (Fin m) ℝ := fun i j ↦ ↑C i.succ j.succ
hBorth : B * Bᵀ = 1
hBdet : B.det = 1
i j : Fin (m + 1)
i' j' : Fin m
⊢ ↑C i'.succ j'.succ = blockEmbedMatrix (fun i j ↦ ↑C i.succ j.succ) i'.succ j'.succ
```

**After (`55734a6fe9f9` build output):**
```text
⚠ [19649/20407] Replayed PhysProof.Algebra.LieGroup.SpecialOrthogonalGivensGeneration
-- 0 errors
```

**Fix diff (`5e7c67167a61..55734a6fe9f9`):**
```diff
diff --git a/PhysProof/Algebra/LieGroup/SpecialOrthogonalGivensGeneration.lean b/PhysProof/Algebra/LieGroup/SpecialOrthogonalGivensGeneration.lean
index 5a49ed9d8..5191cd26c 100644
--- a/PhysProof/Algebra/LieGroup/SpecialOrthogonalGivensGeneration.lean
+++ b/PhysProof/Algebra/LieGroup/SpecialOrthogonalGivensGeneration.lean
@@ -138,8 +138,8 @@ private lemma first_col_e0_eq_blockEmbed {m : ℕ} (C : SpecialOrthogonalGroup (
     have := congr_fun (congr_fun hOT i.succ) j.succ
     simp only [Matrix.mul_apply, Matrix.transpose_apply, Matrix.one_apply] at this
     rw [Fin.sum_univ_succ] at this
-    simp only [hcol, Fin.succ_ne_zero, ite_false, zero_mul, zero_add] at this
-    convert this using 1; simp [Fin.succ_inj]
+    simp only [hcol, Fin.succ_ne_zero, ite_false, zero_mul, zero_add, Fin.succ_inj] at this
+    exact this
   have hBdet : B.det = 1 := by
     have hCeq : C.val = blockEmbedMatrix B := by
       ext i j
@@ -147,7 +147,7 @@ private lemma first_col_e0_eq_blockEmbed {m : ℕ} (C : SpecialOrthogonalGroup (
       · simp [hrow]
       · simp [hrow, Fin.succ_ne_zero]
       · simp [hcol, Fin.succ_ne_zero]
-      · simp [B]
+      · rw [blockEmbedMatrix_succ_succ]
     have := C.prop.2; rw [hCeq, blockEmbedMatrix_det] at this; exact this
   exact ⟨⟨B, hBorth, hBdet⟩,
     Subtype.ext (by
@@ -156,7 +156,7 @@ private lemma first_col_e0_eq_blockEmbed {m : ℕ} (C : SpecialOrthogonalGroup (
       · simp [blockEmbedSO, hrow]
       · simp [blockEmbedSO, hrow, Fin.succ_ne_zero]
       · simp [blockEmbedSO, hcol, Fin.succ_ne_zero]
-      · simp [blockEmbedSO, B])⟩
+      · dsimp only [blockEmbedSO]; rw [blockEmbedMatrix_succ_succ])⟩
 
 private lemma givens_zero_entry (a b : ℝ) (hab : 0 < a ^ 2 + b ^ 2) :
     ∃ θ : ℝ, Real.cos θ * a + Real.sin θ * b = Real.sqrt (a ^ 2 + b ^ 2) ∧
```

### 2.10. `PhysProof/Algebra/LieGroup/SpecialUnitaryRealification.lean`

**Before (`5e7c67167a61` build error text):**
```text
error: PhysProof/Algebra/LieGroup/SpecialUnitaryRealification.lean:192:4: Type mismatch: After simplification, term
  hd
 has type
  @Eq ℂ (↑U 0 0) 1
but is expected to have type
  @Eq ℂ (↑U ⟨0, ⋯⟩ ⟨0, ⋯⟩) (↑1 ⟨0, ⋯⟩ ⟨0, ⋯⟩)
```

**After (`55734a6fe9f9` build output):**
```text
⚠ [19651/20407] Replayed PhysProof.Algebra.LieGroup.SpecialUnitaryRealification
-- 0 errors
```

**Fix diff (`5e7c67167a61..55734a6fe9f9`):**
```diff
diff --git a/PhysProof/Algebra/LieGroup/SpecialUnitaryRealification.lean b/PhysProof/Algebra/LieGroup/SpecialUnitaryRealification.lean
index 843caebe7..c24e0316a 100644
--- a/PhysProof/Algebra/LieGroup/SpecialUnitaryRealification.lean
+++ b/PhysProof/Algebra/LieGroup/SpecialUnitaryRealification.lean
@@ -189,7 +189,8 @@ theorem realification_one_control (U : SU 1) : U = 1 ∧ realification 1 U = 1 :
     fin_cases i
     fin_cases j
     have hd : U.val.det = 1 := U.prop.2
-    simpa only [Matrix.det_fin_one, Matrix.one_apply_eq] using hd
+    rw [Matrix.det_fin_one] at hd
+    exact hd
   exact ⟨hu, hu ▸ (realification 1).map_one⟩
 
 /-- A genuine SU(5) phase rotation in the first two complex coordinates. -/
```

### 2.11. `PhysProof/Algebra/LieGroup/SpecialUnitaryQuaternionAction.lean`

**Before (`5e7c67167a61` build error text):**
```text
error: PhysProof/Algebra/LieGroup/SpecialUnitaryQuaternionAction.lean:211:6: Type mismatch: After simplification, term
  h quatOne
 has type
  @Eq QuaternionSpace (quatMul (↑p.1) (quatConj ↑p.2)) quatOne
but is expected to have type
  @Eq (EuclideanSpace ℝ (Fin 4)) ↑(p.1 * p.2⁻¹) ↑1
```

**After (`55734a6fe9f9` build output):**
```text
⚠ [19737/20407] Replayed PhysProof.Algebra.LieGroup.SpecialUnitaryQuaternionAction
-- 0 errors
```

**Fix diff (`5e7c67167a61..55734a6fe9f9`):**
```diff
diff --git a/PhysProof/Algebra/LieGroup/SpecialUnitaryQuaternionAction.lean b/PhysProof/Algebra/LieGroup/SpecialUnitaryQuaternionAction.lean
index 13e2ca8f7..29350d062 100644
--- a/PhysProof/Algebra/LieGroup/SpecialUnitaryQuaternionAction.lean
+++ b/PhysProof/Algebra/LieGroup/SpecialUnitaryQuaternionAction.lean
@@ -208,6 +208,7 @@ theorem sphereAction_kernel (p : S3 × S3) :
   · intro h
     have hp : p.1 * p.2⁻¹ = 1 := by
       apply Subtype.ext
+      change quatMul p.1.val (quatConj p.2.val) = quatOne
       simpa only [sphereAction, quatMul_quatOne] using h quatOne
     have he : p.1 = p.2 := mul_inv_eq_one.mp hp
     have hq : ∀ v, quatAdjointR3 p.1.val v = v := by
```

### 2.12. `PhysProof/Foundations/QuantumDarwinism/FiniteQuantumRecordDiscrimination.lean`

**Before (`5e7c67167a61` build error text):**
```text
error: PhysProof/Foundations/QuantumDarwinism/FiniteQuantumRecordDiscrimination.lean:213:4: Tactic `simp` failed with a nested error:
maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
error: PhysProof/Foundations/QuantumDarwinism/FiniteQuantumRecordDiscrimination.lean:331:45: unsolved goals
case «0».«0»
d : Type u_1
inst✝¹ : Fintype d
inst✝ : DecidableEq d
⊢ ↑(1 - ⟨Matrix.diagonal fun x ↦ ↑(![1, 0] x), ⋯⟩) 0 0 = 0

case «0».«1»
d : Type u_1
inst✝¹ : Fintype d
inst✝ : DecidableEq d
⊢ ↑(1 - ⟨Matrix.diagonal fun x ↦ ↑(![1, 0] x), ⋯⟩) 0 1 = 0

case «1».«0»
d : Type u_1
inst✝¹ : Fintype d
inst✝ : DecidableEq d
⊢ ↑(1 - ⟨Matrix.diagonal fun x ↦ ↑(![1, 0] x), ⋯⟩) 1 0 = 0
error: PhysProof/Foundations/QuantumDarwinism/FiniteQuantumRecordDiscrimination.lean:344:55: unsolved goals
⊢ ⟪⟨Matrix.diagonal fun x ↦ ↑(![1, 0] x), ⋯⟩, ⟨Matrix.diagonal fun x ↦ ↑↑(if x = 0 then 1 else 1 - 1), ⋯⟩⟫ = 1
error: PhysProof/Foundations/QuantumDarwinism/FiniteQuantumRecordDiscrimination.lean:349:54: unsolved goals
h0 : ↑((basisPOVM.measure basisZero) 0) = 1
⊢ ⟪1 - ⟨Matrix.diagonal fun x ↦ ↑(![1, 0] x), ⋯⟩, ⟨Matrix.diagonal fun x ↦ ↑↑(if x = 0 then 0 else 1), ⋯⟩⟫ = 1
```

**After (`55734a6fe9f9` build output):**
```text
⚠ [19637/20407] Replayed PhysProof.Foundations.QuantumDarwinism.FiniteQuantumRecordDiscrimination
-- 0 errors
```

**Fix diff (`5e7c67167a61..55734a6fe9f9`):**
```diff
diff --git a/PhysProof/Foundations/QuantumDarwinism/FiniteQuantumRecordDiscrimination.lean b/PhysProof/Foundations/QuantumDarwinism/FiniteQuantumRecordDiscrimination.lean
index cdac242c3..5c2989c05 100644
--- a/PhysProof/Foundations/QuantumDarwinism/FiniteQuantumRecordDiscrimination.lean
+++ b/PhysProof/Foundations/QuantumDarwinism/FiniteQuantumRecordDiscrimination.lean
@@ -210,8 +210,8 @@ theorem zState_matrix (r : Prob) :
     (zState r).m = !![(1 + (r : ℂ)) / 2, 0; 0, (1 - (r : ℂ)) / 2] := by
   ext i j
   fin_cases i <;> fin_cases j <;>
-    simp [zState, MState.m, HermitianMat.diagonal, ProbDistribution.coin,
-      ProbDistribution.funlike_apply, -HermitianMat.mat_apply]
+    simp [zState, ← MState.mat_M, MState.coe_ofClassical, HermitianMat.diagonal_mat,
+      Matrix.diagonal, Prob.coe_one_minus, -HermitianMat.mat_apply]
   ring
 
 theorem xState_matrix (r : Prob) :
@@ -331,7 +331,8 @@ def basisPOVM : POVM (Fin 2) (Fin 2) :=
           HermitianMat.diagonal ℂ ![0, 1] := by
         ext i j
         fin_cases i <;> fin_cases j <;>
-          norm_num [HermitianMat.diagonal, -HermitianMat.mat_apply, Matrix.one_apply]
+          norm_num [HermitianMat.mat_sub, HermitianMat.mat_one,
+            HermitianMat.diagonal_mat, Matrix.diagonal, -HermitianMat.mat_apply, Matrix.one_apply]
       rw [he]
       apply HermitianMat.zero_le_iff.mpr
       apply Matrix.posSemidef_diagonal_iff.mpr
@@ -342,15 +343,18 @@ theorem orthogonal_control :
     (basisPOVM.measure basisZero 0 : ℝ) = 1 ∧
     (basisPOVM.measure basisOne 1 : ℝ) = 1 ∧ TrDistance basisZero basisOne = 1 := by
   have h0 : (basisPOVM.measure basisZero 0 : ℝ) = 1 := by
-    norm_num [POVM.measure, basisPOVM, effectPOVM, basisZero, MState.ofClassical,
-      HermitianMat.inner_eq_re_trace, HermitianMat.diagonal, ProbDistribution.coin,
-      ProbDistribution.mk', ProbDistribution.funlike_apply, Matrix.trace,
-      Matrix.mul_apply, Fin.sum_univ_two, -HermitianMat.mat_apply]
+    change ⟪basisPOVM.mats 0, basisZero.M⟫ = 1
+    rw [HermitianMat.inner_eq_re_trace]
+    norm_num [basisPOVM, effectPOVM, basisZero, MState.coe_ofClassical,
+      HermitianMat.diagonal_mat, Matrix.diagonal_mul_diagonal, Matrix.trace_diagonal,
+      Fin.sum_univ_two, -HermitianMat.mat_apply, -MState.mat_M]
   have h1 : (basisPOVM.measure basisOne 1 : ℝ) = 1 := by
-    norm_num [POVM.measure, basisPOVM, effectPOVM, basisOne, MState.ofClassical,
-      HermitianMat.inner_eq_re_trace, HermitianMat.diagonal, ProbDistribution.coin,
-      ProbDistribution.mk', ProbDistribution.funlike_apply, Matrix.trace,
-      Matrix.mul_apply, Fin.sum_univ_two, Matrix.one_apply, -HermitianMat.mat_apply]
+    change ⟪basisPOVM.mats 1, basisOne.M⟫ = 1
+    rw [HermitianMat.inner_eq_re_trace]
+    norm_num [basisPOVM, effectPOVM, basisOne, MState.coe_ofClassical,
+      HermitianMat.mat_sub, HermitianMat.mat_one,
+      HermitianMat.diagonal_mat, Matrix.diagonal, Matrix.trace, Matrix.mul_apply,
+      Fin.sum_univ_two, Matrix.one_apply, -HermitianMat.mat_apply, -MState.mat_M]
   exact ⟨h0, h1, (perfect_readout_iff basisZero basisOne).mp ⟨basisPOVM, h0, h1⟩⟩
 
 assert_pure_kernel effectPOVM
```

### 2.13. `PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcastIndependenceBoundary.lean`

**Before (`5e7c67167a61` build error text):**
```text
error: PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcastIndependenceBoundary.lean:118:15: `dsimp` made no progress
error: PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcastIndependenceBoundary.lean:184:70: unsolved goals
⊢ (MState.ofClassical
          ⟨fun i ↦
            ⟨if
                  ↑i.1 = 1 ∧ ↑i.2.1 = 1 ∧ ↑i.2.2 = 1 ∨
                    ↑i.1 = 1 ∧ ↑i.2.1 = 2 ∧ ↑i.2.2 = 2 ∨
                      ↑i.1 = 2 ∧ ↑i.2.1 = 1 ∧ ↑i.2.2 = 2 ∨ ↑i.1 = 2 ∧ ↑i.2.1 = 2 ∧ ↑i.2.2 = 1 then
                1 / 4
              else 0,
              ⋯⟩,
            ⋯⟩).m
      (1, 1, 1) (1, 1, 1) =
    1 / 4
error: PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcastIndependenceBoundary.lean:232:71: unsolved goals
case pos
s t : Fin 2
e f : E
h✝³ : s = t
h✝² : s = 0
h✝¹ : 0 = t
h✝ : s = t
⊢ (MState.ofClassical
          ⟨fun i ↦ ⟨2⁻¹ * ↑((if i.1 = t then ProbDistribution.constant (0, 0, 0) else parityDist) i.2), ⋯⟩, ⋯⟩).m
      (t, e) (t, f) =
    if e = f then 2⁻¹ * ↑↑(if (0, 0, 0) = f then 1 else 0) else 0

case neg
s t : Fin 2
e f : E
h✝¹ : s = t
h✝ : ¬t = 0
error: PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcastIndependenceBoundary.lean:239:57: unsolved goals
case left
⊢ (MState.ofClassical
          ⟨fun i ↦
            ⟨1 / 2 *
                ↑((if i.1 = 0 then ProbDistribution.constant (0, 0, 0)
                    else
                      ⟨fun i ↦
                        ⟨if
                              ↑i.1 = 1 ∧ ↑i.2.1 = 1 ∧ ↑i.2.2 = 1 ∨
                                ↑i.1 = 1 ∧ ↑i.2.1 = 2 ∧ ↑i.2.2 = 2 ∨
                                  ↑i.1 = 2 ∧ ↑i.2.1 = 1 ∧ ↑i.2.2 = 2 ∨ ↑i.1 = 2 ∧ ↑i.2.1 = 2 ∧ ↑i.2.2 = 1 then
                            1 / 4
                          else 0,
                          ⋯⟩,
                        ⋯⟩)
                    i.2),
              ⋯⟩,
error: PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcastIndependenceBoundary.lean:280:89: unsolved goals
case «0»
⊢ ((Matrix.diagonal fun x ↦ if x = 0 then 1 else 0) *
          (MState.ofClassical ⟨fun i ↦ ⟨if i = 0 then 0 else 1 / 2, ⋯⟩, ⋯⟩).m).trace.re =
    0

case «1»
⊢ ((Matrix.diagonal fun x ↦ if x = 0 then 0 else 1) *
          (MState.ofClassical ⟨fun i ↦ ⟨if i = 0 then 0 else 1 / 2, ⋯⟩, ⋯⟩).m).trace.re =
    1
error: PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcastIndependenceBoundary.lean:305:12: Tactic `simp` failed with a nested error:
maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
error: PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcastIndependenceBoundary.lean:335:90: unsolved goals
case pos
α : Type u_1
β : Type u_2
inst✝³ : Fintype α
inst✝² : Fintype β
inst✝¹ : DecidableEq α
inst✝ : DecidableEq β
p : ProbDistribution α
q : ProbDistribution β
a : α
c : β
b : α
d : β
h : a = b
k : c = d
⊢ ↑↑(p b) * ↑↑(q d) = (MState.ofClassical ⟨fun x ↦ p x.1 * q x.2, ⋯⟩).m (b, d) (b, d)

error: PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcastIndependenceBoundary.lean:356:17: Type mismatch: After simplification, term
  h12
 has type
  @Eq (MState (Q × Q)) (pair12 (σ ⊗ᴹ (σ ⊗ᴹ σ))) (σ ⊗ᴹ σ)
but is expected to have type
  @Eq (MState (Q × Q)) (σ ⊗ᴹ (σ ⊗ᴹ σ)).assoc'.traceRight (σ ⊗ᴹ σ)
error: PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcastIndependenceBoundary.lean:388:75: unsolved goals
case pos
s t : Fin 2
e f : E
h✝¹ : s = t
h✝ : e = f
⊢ (MState.ofClassical ⟨fun i ↦ ⟨2⁻¹ * ↑((referenceDist i.1) i.2), ⋯⟩, ⋯⟩).m (t, f) (t, f) =
    2⁻¹ * ↑↑((referenceDist t) f)

case neg
s t : Fin 2
e f : E
h✝¹ : s = t
h✝ : ¬e = f
⊢ (MState.ofClassical ⟨fun i ↦ ⟨2⁻¹ * ↑((referenceDist i.1) i.2), ⋯⟩, ⋯⟩).m (t, e) (t, f) = 0

case neg
s t : Fin 2
error: PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcastIndependenceBoundary.lean:509:64: unsolved goals
case pos
s t : Fin 2
a b : Q
h✝³ : s = t
h✝² : s = 0
h✝¹ : 0 = t
h✝ : s = t
⊢ (MState.ofClassical ⟨fun i ↦ ⟨2⁻¹ * ↑((if i.1 = t then ProbDistribution.constant 0 else recordDist) i.2), ⋯⟩, ⋯⟩).m
      (t, a) (t, b) =
    if a = b then 2⁻¹ * ↑↑(if 0 = b then 1 else 0) else 0

case neg
s t : Fin 2
a b : Q
h✝¹ : s = t
h✝ : ¬t = 0
⊢ (MState.ofClassical ⟨fun i ↦ ⟨2⁻¹ * ↑((if i.1 = 0 then ProbDistribution.constant 0 else recordDist) i.2), ⋯⟩, ⋯⟩).m
error: PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcastIndependenceBoundary.lean:563:74: unsolved goals
α : Type u_1
inst✝¹ : Fintype α
inst✝ : DecidableEq α
q : Fin 2 → ProbDistribution α
s : Fin 2
⊢ ↑((push ⟨fun i ↦ ⟨2⁻¹ * ↑((q i.1) i.2), ⋯⟩, ⋯⟩ Prod.fst) s) = 2⁻¹
error: PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcastIndependenceBoundary.lean:595:16: Tactic `rewrite` failed: Did not find an occurrence of the pattern
  Real.log (1 / 4)
in the target expression
  1 / 4 * (2 * Real.log 2) + 1 / 4 * (2 * Real.log 2) + 1 / 2 * Real.log 2 = 3 / 2 * Real.log 2

⊢ 1 / 4 * (2 * Real.log 2) + 1 / 4 * (2 * Real.log 2) + 1 / 2 * Real.log 2 = 3 / 2 * Real.log 2
error: PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcastIndependenceBoundary.lean:608:12: Tactic `simp` failed with a nested error:
maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
```

**After (`55734a6fe9f9` build output):**
```text
⚠ [19629/20407] Replayed PhysProof.Foundations.QuantumDarwinism.SpectrumBroadcastIndependenceBoundary
-- 0 errors
```

**Fix diff (`5e7c67167a61..55734a6fe9f9`):**
```diff
diff --git a/PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcastIndependenceBoundary.lean b/PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcastIndependenceBoundary.lean
index 568ca2cc5..5d34e3c07 100644
--- a/PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcastIndependenceBoundary.lean
+++ b/PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcastIndependenceBoundary.lean
@@ -73,6 +73,18 @@ def push {α β : Type*} [Fintype α] [Fintype β] [DecidableEq β]
     [DecidableEq α] [DecidableEq β] (ρ : MState α) (σ : MState β)
     (a b : α) (c d : β) : (ρ.prod σ).m (a,c) (b,d) = ρ.m a b * σ.m c d := rfl
 
+private theorem ofClassical_m {α : Type*} [Fintype α] [DecidableEq α]
+    (p : ProbDistribution α) :
+    (MState.ofClassical p).m = Matrix.diagonal (fun x => (p x : ℂ)) := rfl
+
+@[simp] private theorem mk'_coe {α : Type*} [Fintype α]
+    (f : α → ℝ) (h₁ : ∀ i, 0 ≤ f i) (hN : ∑ i, f i = 1) (a : α) :
+    (ProbDistribution.mk' f h₁ hN a : ℝ) = f a := rfl
+
+@[simp] private theorem prod_coe {α β : Type*} [Fintype α] [Fintype β]
+    (p : ProbDistribution α) (q : ProbDistribution β) (x : α × β) :
+    (ProbDistribution.prod p q x : ℝ) = (p x.1 : ℝ) * (q x.2 : ℝ) := rfl
+
 /-- Finite summation really is the partial trace of the diagonal quantum state. -/
 theorem classical_traceRight {α β : Type*} [Fintype α] [Fintype β]
     [DecidableEq α] [DecidableEq β] (p : ProbDistribution (α × β)) :
@@ -115,7 +127,7 @@ def parityState : MState E := MState.ofClassical parityDist
 
 /-- One fragment is uniform on records 1 and 2. -/
 def recordDist : ProbDistribution Q := .mk' (fun a => if a.val = 0 then 0 else 1 / 2)
-  (fun a => by dsimp; split <;> norm_num) (by norm_num [Fin.sum_univ_succ])
+  (fun a => by split <;> norm_num) (by norm_num [Fin.sum_univ_succ])
 
 /-- The actual one-fragment state in the parity branch. -/
 def recordState : MState Q := MState.ofClassical recordDist
@@ -182,12 +194,12 @@ theorem parity_singles : parityState.traceRight = recordState ∧
 
 /-- A retained diagonal entry detects the three-fragment correlation. -/
 theorem parity_entry : parityState.m (1,1,1) (1,1,1) = (1 / 4 : ℂ) := by
-  norm_num [parityState, classical_apply, parityDist, parityProb, ProbDistribution.mk']
+  norm_num [parityState, classical_apply, parityDist, parityProb]
 
 /-- The corresponding entry in the genuine product reference. -/
 theorem independent_entry : independentState.m (1,1,1) (1,1,1) = (1 / 8 : ℂ) := by
   simp only [independentState, prod_apply, recordState, classical_apply, ite_true]
-  norm_num [recordDist, ProbDistribution.mk']
+  norm_num [recordDist]
 
 /-- All product factors would be fixed by the marginals; their joint entry is wrong. -/
 theorem parity_not_product : ¬ ∃ a b c : MState Q, parityState = a.prod (b.prod c) := by
@@ -231,15 +243,14 @@ theorem joint_blocks (s t : Fin 2) (e f : E) :
     jointState.m (s,e) (t,f) =
       if s = t then (1 / 2 : ℂ) * (conditionalState s).m e f else 0 := by
   simp only [jointState, classical_apply, conditionalState, conditionalDist, zeroState,
-    parityState, broadcastDist, ProbDistribution.mk', ProbDistribution.funlike_apply]
+    parityState, broadcastDist, mk'_coe]
   split_ifs <;> simp_all
 
 /-- The constructed full states disagree at a specific recorded configuration. -/
 theorem joint_entry_gap : jointState.m (1,1,1,1) (1,1,1,1) = (1/8 : ℂ) ∧
     jointReference.m (1,1,1,1) (1,1,1,1) = (1/16 : ℂ) := by
   constructor <;> norm_num [jointState, jointReference, classical_apply, broadcastDist,
-    conditionalDist, referenceDist, parityDist, parityProb, recordDist,
-    ProbDistribution.prod, ProbDistribution.mk']
+    conditionalDist, referenceDist, parityDist, parityProb, recordDist]
 
 /-- The existing matrix trace distance separates distinct density matrices. -/
 theorem traceDistance_pos_of_ne {d : Type*} [Fintype d] [DecidableEq d]
@@ -284,9 +295,9 @@ theorem record_readout : recordPOVM.measure recordState = ProbDistribution.const
   change ⟪recordPOVM.mats s, recordState.M⟫_ℝ = _
   rw [HermitianMat.inner_eq_re_trace]
   fin_cases s <;>
-    norm_num [recordPOVM, recordState, recordDist, MState.coe_ofClassical,
+    norm_num [recordPOVM, recordState, recordDist, ofClassical_m,
       HermitianMat.diagonal_mat, Matrix.diagonal_mul_diagonal, Matrix.trace_diagonal,
-      Fin.sum_univ_succ, ProbDistribution.mk', ProbDistribution.constant]
+      Fin.sum_univ_succ]
 
 /-- The other branch carries a genuinely different local density state. -/
 def zeroRecord : MState Q := MState.ofClassical (ProbDistribution.constant 0)
@@ -299,9 +310,9 @@ theorem zero_readout : recordPOVM.measure zeroRecord = ProbDistribution.constant
   change ⟪recordPOVM.mats s, zeroRecord.M⟫_ℝ = _
   rw [HermitianMat.inner_eq_re_trace]
   fin_cases s <;>
-    norm_num [recordPOVM, zeroRecord, MState.coe_ofClassical,
+    norm_num [recordPOVM, zeroRecord, ofClassical_m,
       HermitianMat.diagonal_mat, Matrix.diagonal_mul_diagonal, Matrix.trace_diagonal,
-      Fin.sum_univ_succ, ProbDistribution.constant]
+      Fin.sum_univ_succ]
   all_goals norm_num [Fin.ext_iff]
   all_goals rfl
 
@@ -311,12 +322,12 @@ theorem records_orthogonal : zeroRecord.m * recordState.m = 0 := by
   rw [Matrix.diagonal_mul_diagonal]
   ext a b
   fin_cases a <;> fin_cases b <;>
-    norm_num [Matrix.diagonal, recordDist, ProbDistribution.mk', ProbDistribution.constant]
+    norm_num [Matrix.diagonal, recordDist]
 
 /-- The actual spectral entropy of the parity branch. -/
 theorem parity_entropy : Sᵥₙ parityState = 2 * Real.log 2 := by
   rw [parityState, Sᵥₙ_ofClassical]
-  norm_num [Hₛ, H₁, parityDist, parityProb, ProbDistribution.mk',
+  norm_num [Hₛ, H₁, parityDist, parityProb,
     Fintype.sum_prod_type, Fin.sum_univ_succ, Q, Real.negMulLog, Real.log_div,
     show Real.log 4 = 2 * Real.log 2 by
       rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.log_pow]; norm_num]
@@ -325,7 +336,7 @@ theorem parity_entropy : Sᵥₙ parityState = 2 * Real.log 2 := by
 /-- The actual one-fragment spectral entropy. -/
 theorem record_entropy : Sᵥₙ recordState = Real.log 2 := by
   rw [recordState, Sᵥₙ_ofClassical]
-  norm_num [Hₛ, H₁, recordDist, ProbDistribution.mk', Fin.sum_univ_succ,
+  norm_num [Hₛ, H₁, recordDist, Fin.sum_univ_succ,
     Real.negMulLog, Real.log_div]
   ring
 
@@ -336,7 +347,7 @@ theorem classical_prod {α β : Type*} [Fintype α] [Fintype β]
   apply MState.ext_m
   ext ⟨a, c⟩ ⟨b, d⟩
   by_cases h : a = b <;> by_cases k : c = d <;>
-    simp [prod_apply, classical_apply, h, k, ProbDistribution.prod]
+    simp [prod_apply, classical_apply, h, k, prod_coe]
 
 /-- Identical independent records have the expected three actual pair marginals. -/
 theorem homogeneous_pairs (σ : MState Q) :
@@ -353,7 +364,7 @@ theorem homogeneous_pairs (σ : MState Q) :
     ext ⟨a, c, e⟩ ⟨b, d, f⟩
     change σ.m a b * (σ.m e f * σ.m c d) = σ.m a b * (σ.m c d * σ.m e f)
     ring
-  exact ⟨h12, by simpa [pair13, hs] using h12, by simp [pair23]⟩
+  exact ⟨h12, by simpa [pair13, pair12, hs] using h12, by simp [pair23]⟩
 
 /-- The independent reference has independent pairs, computed by partial trace. -/
 theorem independent_pairs : pair12 independentState = recordState.prod recordState ∧
@@ -377,7 +388,7 @@ theorem conditional_pairs (s : Fin 2) :
   rw [referenceConditional_eq]
   by_cases h : s = 0
   · simp [conditionalState, h]
-  · simp only [conditionalState, h, if_false]
+  · simp only [conditionalState, h, ite_false]
     exact ⟨parity_pair12.trans independent_pairs.1.symm,
       parity_pair13.trans independent_pairs.2.1.symm,
       parity_pair23.trans independent_pairs.2.2.symm⟩
@@ -386,8 +397,7 @@ theorem conditional_pairs (s : Fin 2) :
 theorem reference_blocks (s t : Fin 2) (e f : E) :
     jointReference.m (s,e) (t,f) =
       if s = t then (1 / 2 : ℂ) * (referenceConditional s).m e f else 0 := by
-  simp only [jointReference, classical_apply, referenceConditional, broadcastDist,
-    ProbDistribution.mk', ProbDistribution.funlike_apply]
+  simp only [jointReference, classical_apply, referenceConditional, broadcastDist, mk'_coe]
   split_ifs <;> simp_all
 
 /-- Keep the system and fragments 1 and 2, tracing out fragment 3. -/
@@ -508,7 +518,7 @@ theorem jointRecord_blocks (s t : Fin 2) (a b : Q) :
     jointRecord.m (s,a) (t,b) =
       if s = t then (1/2 : ℂ) * (localRecord s).m a b else 0 := by
   simp only [jointRecord, jointRecordDist, classical_apply, localRecord, zeroRecord,
-    recordState, broadcastDist, ProbDistribution.mk', ProbDistribution.funlike_apply]
+    recordState, broadcastDist, mk'_coe]
   split_ifs <;> simp_all
 
 /-- The computed single-fragment state really is a partial trace of the full example. -/
@@ -566,7 +576,7 @@ theorem broadcast_system {α : Type*} [Fintype α] [DecidableEq α]
   apply ProbDistribution.ext
   intro s
   apply Subtype.ext
-  simp [push_apply, broadcastDist, ProbDistribution.mk', Fintype.sum_prod_type,
+  simp [push_apply, broadcastDist, mk'_coe, Fintype.sum_prod_type,
     Finset.sum_ite_irrel, ← Finset.mul_sum, ProbDistribution.uniform]
 
 /-- The recorded system has strictly positive entropy, rather than a single fixed label. -/
@@ -577,40 +587,26 @@ theorem system_entropy : Sᵥₙ jointState.traceRight = Real.log 2 := by
 theorem joint_entropy : Sᵥₙ jointState = 2 * Real.log 2 := by
   rw [jointState, Sᵥₙ_ofClassical]
   norm_num [Hₛ, H₁, broadcastDist, conditionalDist, parityDist, parityProb,
-    ProbDistribution.mk', ProbDistribution.constant, Fintype.sum_prod_type,
-    Fin.sum_univ_succ, Q, Real.negMulLog, Real.log_div,
+    Fintype.sum_prod_type, Fin.sum_univ_succ, Q, Real.negMulLog, Real.log_div,
     show Real.log 8 = 3 * Real.log 2 by
       rw [show (8 : ℝ) = 2 ^ 3 by norm_num, Real.log_pow]; norm_num]
-  all_goals norm_num [Fin.ext_iff]
-  all_goals ring
+  ring
 
 theorem jointRecord_entropy : Sᵥₙ jointRecord = (3/2 : ℝ) * Real.log 2 := by
   rw [jointRecord, Sᵥₙ_ofClassical]
   norm_num [Hₛ, H₁, jointRecordDist, broadcastDist, recordDist,
-    ProbDistribution.mk', ProbDistribution.constant, Fintype.sum_prod_type,
-    Fin.sum_univ_succ, Q, Real.negMulLog, Real.log_div,
-    show Real.log 4 = 2 * Real.log 2 by
-      rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.log_pow]; norm_num]
-  all_goals norm_num [Fin.ext_iff]
-  all_goals rw [Real.log_div (by norm_num : (1 : ℝ) ≠ 0) (by norm_num : (4 : ℝ) ≠ 0),
-    Real.log_one,
+    Fintype.sum_prod_type, Fin.sum_univ_succ, Q, Real.negMulLog, Real.log_div,
     show Real.log 4 = 2 * Real.log 2 by
       rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.log_pow]; norm_num]
-  all_goals ring
+  ring
 
 theorem local_mixture_entropy : Sᵥₙ jointRecord.traceLeft = (3/2 : ℝ) * Real.log 2 := by
   rw [jointRecord, classical_traceLeft, Sᵥₙ_ofClassical]
   norm_num [Hₛ, H₁, push_apply, jointRecordDist, broadcastDist, recordDist,
-    ProbDistribution.mk', ProbDistribution.constant, Fintype.sum_prod_type,
-    Fin.sum_univ_succ, Q, Real.negMulLog, Real.log_div,
-    show Real.log 4 = 2 * Real.log 2 by
-      rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.log_pow]; norm_num]
-  all_goals norm_num [Fin.ext_iff]
-  all_goals rw [Real.log_div (by norm_num : (1 : ℝ) ≠ 0) (by norm_num : (4 : ℝ) ≠ 0),
-    Real.log_one,
+    Fintype.sum_prod_type, Fin.sum_univ_succ, Q, Real.negMulLog, Real.log_div,
     show Real.log 4 = 2 * Real.log 2 by
       rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.log_pow]; norm_num]
-  all_goals ring
+  ring
 
 /-- Actual quantum mutual information, earned from the actual reduced density state. -/
 theorem single_mutualInfo : qMutualInfo (jointSingle jointState) = Real.log 2 := by
```

---

## 3. Kernel Checks Run at Landing and Extended Across Every Capstone and `_unconditional` Companion

### 3.1. Initial 4-Theorem 6-Checker Replay at Landing
- **Runner:** `python3 scripts/verify-kernels.py --threads 20`
- **Receipt SHA-256:** `deadc042a4ccf399e9dfe0259850891ec3237b7a1136c732046f1180cf6486fb`
- **Checked Theorems (4):**
  1. `PhysProof.EuclideanSpin.vectorAction_preserves_quadratic`
  2. `PhysProof.PoissonSpatial.poissonSpatialLaplace_eq`
  3. `PhysProof.PoissonMinkowski.sprinkling_expected_count`
  4. `PhysProof.E8.e8CompactSimpleGroup`
- **Result:** All 6 external checkers (`Lean paranoid`, `lean4lean`, `nanoda`, `con-leche`, `con-ron`, `Lean default`) accepted (`passed: true`, `commit_bound: true`).

### 3.2. Extended 6-Checker Replay Across All 149 Capstone and `_unconditional` Companion Declarations (`44` Modules)

We resolved every `_unconditional` companion declaration in `PhysProof/` (`81` declarations), every `.sorry-db` `capstone`-tagged declaration (`15` declarations), every `.conditional-form-report.json` conditional-form theorem (`24` declarations), and all paired base/capstone theorems across `PhysProof/Targets/*.lean`, `PhysProof/Foundations/ItFromBit/ItFromBit.lean`, `PhysProof/Foundations/Awareness/PhysProof.lean`, and `PhysProof/Foundations/Awareness/Rich.lean` — totaling **149 distinct declarations across 44 modules**.

First, `Lean.collectAxioms` was evaluated in-environment for all 149 declarations, partitioning them into three exact cohorts (`0` declarations use compiler `_native.native_decide` axioms):

| Cohort | Declarations | Modules | Export Size (bytes) | Export SHA-256 | Transitive Decls | `Lean paranoid` | `lean4lean` | `nanoda` | `con-leche` | `con-ron` | `Lean default` |
|---|---:|---:|---:|---|---:|---|---|---|---|---|---|
| **1. Pure-kernel** (`propext`, `Classical.choice`, `Quot.sound` only) | **98** | 36 | `650368022` | `b0037ec28c000b0555b18df4cc71414023106f6d60391c3f4f23e808ded005fe` | `77205` | **ACCEPT** | **ACCEPT** (`77,205`) | **ACCEPT** | **ACCEPT** (`77,204` + `59` in-process) | **ACCEPT** (`77,204` + `59` in-process) | **ACCEPT** |
| **2. Project-axiom-bearing** (declared project axioms, `0` `sorryAx`) | **45** | 16 | `763552400` | `9ba39155d0afb3a7f02d1e405fbf09a1faf2f0712fc03e73aad1051043c88d51` | `80382` | **ACCEPT** | **ACCEPT** (`80,382`) | REJECT/PANIC (`exit 101`) | REJECT/DECLINE (non-std axiom) | REJECT/DECLINE (non-std axiom) | **ACCEPT** |
| **3. `sorryAx`-bearing** (open / permanent metatheory sorrys) | **6** | 5 | `198179955` | `540c3920b47ebf36aaeb58396d4d519693af75b34043a240c8f9227fad16b7dc` | `33274` | **ACCEPT** | **ACCEPT** (`33,274`) | REJECT/PANIC (`exit 101`) | DECLINE (`6` skipped via `sorryAx`) | DECLINE (`6` skipped via `sorryAx`) | **ACCEPT** |

Retained checker logs in this directory:
- `META/gemini-rc2-integration-2026-10-31/pure_98_paranoid.log` (`exit 0` — all 6 checkers accept all 98 pure-kernel capstones and `_unconditional` companions, including `PhysProof.it_from_bit`, `PhysProof.Awareness.physproof_isAware`, `PhysProof.Awareness.physproof_isAware_unconditional`, `PhysProof.Awareness.physproof_isAwareRich`, `PhysProof.stones_theorem`, `PhysProof.stones_theorem_unconditional`, `PhysProof.berryKeatingConjecture`, `PhysProof.berryKeatingConjecture_unconditional`, `PhysProof.wightman_to_haagKastler`, `PhysProof.OS_reconstruction`, `PhysProof.Constructive.transferMatrix_positive`, `PhysProof.Constructive.yang_mills_continuum_limit`, `PhysProof.Constructive.yang_mills_continuum_limit_unconditional`, `PhysProof.it_from_bit_not_LHV`, `PhysProof.it_from_bit_not_LHV_unconditional`, `PhysProof.universal_approximation_scalar_unconditional`, `PhysProof.PregeometryTarget.bits_to_geometry_unconditional`, `PhysProof.PregeometryTarget.geometry_to_gravity_unconditional`, `PhysProof.PregeometryTarget.gravity_to_matter_unconditional`, `PhysProof.PregeometryTarget.pregeometry_thesis_unconditional`, `PhysProof.PregeometryTarget.the_bootstrap_unconditional`, `PhysProof.HolographicEntropy.bousso_covariant_entropy_bound_unconditional`, `PhysProof.HolographicEntropy.casini_bekenstein_from_relative_entropy_unconditional`, `PhysProof.HolographicEntropy.holographic_principle_unconditional`, `PhysProof.HolographicEntropy.entanglement_is_geometry_unconditional`, etc.).
- `META/gemini-rc2-integration-2026-10-31/axiom_44_paranoid.log` (historical filename; serialized cohort has **45** project-axiom-bearing declarations across **16** modules; `Lean paranoid`, `lean4lean` across `80,382` declarations, and `Lean default` accept; `nanoda` rejects and panics with `exit 101` on missing non-standard axiom declarations; `con-leche` and `con-ron` reject/decline non-standard project axioms; none of these outcomes discharges the project axioms).
- `META/gemini-rc2-integration-2026-10-31/sorry_7_paranoid.log` (historical filename; serialized cohort has **6** `sorryAx`-bearing declarations across **5** modules; `Lean paranoid`, `lean4lean` across `33,274` declarations, and `Lean default` accept; `nanoda` rejects and panics with `exit 101` on missing `sorryAx`/non-standard declarations; `con-leche` and `con-ron` decline non-standard axioms and skip 6 `sorryAx` declarations; none of these outcomes discharges `sorryAx`).

---

## 4. Six Stale Gemini Claims Released (`s983` and `s1011`)

All six stale active claims from sessions `983` and `1011` (`s983-val-cognition-vericoding`, `s983-val-cosmo-qg`, `s983-val-qg-cm-qi`, `s983-val-sm-hadron-bell`, `s1011-val-cm-cosmo-w33`, `s1011-val-gr-digital-w33`) were released in `.git/physproof-coordination/registry.json` from this isolated worktree without entering the `main` checkout (receipt: `META/gemini-rc2-integration-2026-10-31/stale-claims-release.json`).

---

## 5. Status of the Three `4.30.0-rc1` Documentation Files

Skipped per directive (`"Update the three docs that still say 4.30.0-rc1 only if Claude's publish thread has not already claimed them in the registry; otherwise skip and say so"`): Claude's publish thread already claimed `docs/MATHLIB-BLOCKERS-REPORT.md` and `META/claude-project/PROJECT-INSTRUCTIONS.md` under task `claude-rc2-version-docs-2026-10-31` and submitted source commit `311f38b046a32c3ba26983744c166481d6526f92` (branch tip `2cb56d2135fd3d5f802948b2b7cb656dd1456d90`, now on `main` through `934963af8` / `8662eb646`) updating `README.md`, `docs/GOTCHAS.md`, `docs/MATHLIB-BLOCKERS-REPORT.md`, and `META/claude-project/PROJECT-INSTRUCTIONS.md`.

### Source-to-Export Binding Receipt & Peer Review Refinements (`export-binding-receipt.json`)

Following Codex's external peer review artifact (`/home/mischa/.codex/worktrees/rc2-adversarial-audit-2026-10-31/PhysProof/META/codex-rc2-audit-2026-10-31/quantuminfo/peer-kernel-review/report.md`, SHA-256 `879e7c0e935ee0f93f22ce2bcd24448663b05603efdb3f6ae6ae8b71ed8baaf4`), `export-binding-receipt.json` records:
- Exact cohort declaration & module counts: **98 pure-kernel declarations across 36 modules**, **45 project-axiom-bearing declarations across 16 modules** (logged in `axiom_44_paranoid.log`), and **6 `sorryAx`-bearing declarations across 5 modules** (logged in `sorry_7_paranoid.log`), totaling **149 distinct declarations across 44 modules**.
- Checker count note on the pure-kernel export: `lean4lean` reports `77,205` declarations; `con-leche` and `con-ron` report `77,204` file records plus 2 inductive blocks (`Lean.Syntax` and `PhysProof.BFInstruction`, 59 generated records) modeled in-process and checked by the fold.
- Exact `nanoda`, `con-leche`, and `con-ron` outcomes on the two non-pure cohorts (`nanoda` exits 101 when encountering stripped non-standard axioms or `sorryAx`; `con-leche` and `con-ron` decline non-standard axioms and skip `sorryAx` declarations; none of those outcomes discharges the project axioms or `sorryAx`).
- Exact Git `%P` parent arrays in `integration-record.json` (`merge_order[].parents`) alongside `logical_predecessors`.
- **Retrospective command/log inventory qualification (`unverified_exact_source_to_export_binding`):** Because the three `/tmp/capstone_kernel_replay_rc2/*.export` files generated during the initial `af1fdd970` run were deleted after log capture and `lake check --from-export` passes the generic filename `solution` to each checker, `export-binding-receipt.json` is an explicit retrospective command/log inventory with **unverified exact-source-to-export binding** (and does not replace or widen the separate 4-theorem landing certificate `deadc042a4ccf399e9dfe0259850891ec3237b7a1136c732046f1180cf6486fb`). It records all 9 relevant toolchain/checker executable SHA-256s (including `leanchecker` for `Lean default`), the 44 source SHA-256s in this worktree, and the 44 retained `.olean` SHA-256s/byte sizes in `/home/mischa/projects/PhysProof/.worktrees/gemini-lean436-post-prep-compat-2026-10-30`.
