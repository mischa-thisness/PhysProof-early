# `lean436-poisson-minkowski-b-2026-10-30` — `PoissonMinkowski` Batch B RC2 Port

- **Task ID:** `lean436-poisson-minkowski-b-2026-10-30`
- **Owner:** `Gemini 4 Argon`
- **Branch:** `gemini/lean436-poisson-minkowski-b-2026-10-30`
- **Base SHA:** `0da505e79193dd3a693e5d454d2080204c23aebd` (`lean436-poisson-minkowski-a-2026-10-30`)
- **Toolchain:** `leanprover/lean4:v4.36.0-rc2`
- **Validation Command:** `PHYSPROOF_AGENT="Gemini 4 Argon" PHYSPROOF_INVESTIGATION_ID="lean436-poisson-minkowski-b-2026-10-30" LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof.Physics.QFT.FreeField.PoissonMinkowskiDensityStrongLaw`
- **Validation Result:** `Build completed successfully (18315 jobs).` (`exit_code: 0`)
- **Retained Build Log:** `META/lean436-poisson-minkowski-b-2026-10-30/build-minkowski-b.log` (`902d2d6a37ab335ccf3100260d6a3e8d30e24ff5e040a22c4a3c34fc67612c6c`, `2188410` bytes)
- **Kernel Guards:** `119` `assert_pure_kernel` guards across all 7 modules (`0` `sorry`, `0` custom axioms)

## Owned Source SHA-256s

| Module | Before SHA-256 | After SHA-256 | Bytes | Changed | Guards |
|---|---|---|---:|---|---:|
| `PhysProof/Physics/QFT/FreeField/PoissonMinkowskiSimplicity.lean` | `afb31ca274863cb81cc65494ca739a92cccd4ccccd05a91b6e044b6bea53afd7` | `7908d3871ea6cb61d29281551412e53465cc64c8be4604da240b04b3234912e6` | `12267` | `True` | `11` |
| `PhysProof/Physics/QFT/FreeField/PoissonMinkowskiDistinctCount.lean` | `dd41b80535fa0515555102576178bb5a93a68cca30da50516fc85dbf03e31f53` | `49b1f4169fa57a4592bb141d9c6a05aef3cf1503ce18574db356bae959876c7a` | `13569` | `True` | `14` |
| `PhysProof/Physics/QFT/FreeField/PoissonMinkowskiCausalSet.lean` | `fa97e85c2a7a32f254501a364a9b3ec254607c168ae4eb33b9fb77c9a1b425c8` | `ecc26e4bd3cc080d6a487a2fb906058764254fd20d6e51be20452705d1d636f3` | `26649` | `True` | `22` |
| `PhysProof/Physics/QFT/FreeField/PoissonMinkowskiInfiniteTotal.lean` | `9b120e6e9dfb8faca1bf8a6c8ce24bd1cb0623625f4ecb18feec0ac9ab1541f5` | `86590958117e214cefb0000f39d181f74ef66950c68d9da8d2c14e334fdd9f80` | `13064` | `True` | `15` |
| `PhysProof/Physics/QFT/FreeField/PoissonMinkowskiEmbeddingBoundary.lean` | `8ae910f45c8d81f32dd12761178913eb4bf7807146c3ede69474dc07b570bc04` | `8ae910f45c8d81f32dd12761178913eb4bf7807146c3ede69474dc07b570bc04` | `9515` | `False` | `15` |
| `PhysProof/Physics/QFT/FreeField/PoissonMinkowskiCountConcentration.lean` | `e6acbd11a53314c50d0c32e72d5f26dbd961bdb23628592c82c0042a88fd824f` | `dcba41d7963280652f3941a77b8b7384be0e9d3fb8c0603cf1acc6a4027ae6f8` | `23749` | `True` | `29` |
| `PhysProof/Physics/QFT/FreeField/PoissonMinkowskiDensityStrongLaw.lean` | `bb8967e9f42ff8b0f8f2175aea0237b6513efa121ceb33a65a429b187c26360e` | `bb8967e9f42ff8b0f8f2175aea0237b6513efa121ceb33a65a429b187c26360e` | `11990` | `False` | `13` |

## Dependency Chain & Retained Build Logs

- `lean436-poisson-minkowski-a-2026-10-30` (`0da505e79193dd3a693e5d454d2080204c23aebd`): `META/lean436-poisson-minkowski-a-2026-10-30/build-minkowski-a.log` (`61c9b20c43a2d638923173a8353f381a660c04d2caf3e1845fe0e5370f375cc6`, `2093637` bytes)
- `lean436-poisson-spatial-batch2-2026-10-30` (`c668fe113b93ca5e9ce76af4242cb8f53d91c8b0`): `META/lean436-poisson-spatial-batch2-2026-10-30/build-batch2.log` (`ac9673570258adcc5ce5a5dea51bc88b4dadefee1d9fb37acaabfe708c96878f`, `472169` bytes)
- `lean436-poisson-spatial-2026-10-30` (`2a67d84f9874636626da22555a56b3fd0c66b6b8`): `META/lean436-poisson-spatial-2026-10-30/build-poisson-spatial.log` (`e20e3ec8ba6138a3a850a6429a0f2dd4890b95513b43a28ced2aa8b94cc1076e`)
