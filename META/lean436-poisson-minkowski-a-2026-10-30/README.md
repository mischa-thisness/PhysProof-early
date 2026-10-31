# Lean 4.36.0-rc2 Compatibility: `PoissonMinkowski` Batch A (`lean436-poisson-minkowski-a-2026-10-30`)

## Provenance & Scope
- **Task ID**: `lean436-poisson-minkowski-a-2026-10-30`
- **Owner**: `Gemini 4 Argon`
- **Branch**: `gemini/lean436-poisson-minkowski-a-2026-10-30`
- **Base SHA (Batch 2)**: `c668fe113b93ca5e9ce76af4242cb8f53d91c8b0` (`lean436-poisson-spatial-batch2-2026-10-30`, preserved build log `META/lean436-poisson-spatial-batch2-2026-10-30/build-batch2.log` SHA-256 `ac9673570258adcc5ce5a5dea51bc88b4dadefee1d9fb37acaabfe708c96878f`, `472169` bytes)
- **Batch 1 SHA**: `2a67d84f9874636626da22555a56b3fd0c66b6b8` (`lean436-poisson-spatial-2026-10-30`, build receipt log SHA-256 `e20e3ec8ba6138a3a850a6429a0f2dd4890b95513b43a28ced2aa8b94cc1076e`)
- **Shared Candidate Base SHA**: `1f5cd4b37190a7696ff7f14e2a3adc7d012343c5`
- **Main Cutoff SHA**: `52e2b95502ea4ed8d87783169da5fb2cf707469a`
- **Toolchain**: `leanprover/lean4:v4.36.0-rc2` (`lean-toolchain` SHA-256 `11c697aebe5b539d74f5069e497a588e7dfab1c4eeb74313f28357e351c55ca3`)
- **Manifest**: `lake-manifest.json` SHA-256 `13efc4c7b4ddfc0a446875e15193889961436599e895d7f661621b0483696724` (`mathlib` `9d581dfff2e41de989072ea63abf3daf69311520`, `quantumInfo` `9eed7dc0387f29f24f6f746163d4d9613de0c680`)

## Owned Source Hashes & Pure Kernel Guards
| File | Base SHA-256 (`c668fe113b`) | RC2 SHA-256 | `assert_pure_kernel` Guards |
|---|---|---|---|
| `PhysProof/Physics/QFT/FreeField/PoissonMinkowskiCovariance.lean` | `2d4a983b399d76d3558fbaeabac5f8595d2cb63edfb57c799eb9cf88d21f6c64` (14246 B) | `b89b541a32e9b5f51212c75f3fb058a31b89feb9c1760d222c5cd6b82774497e` (13826 B) | 9 |
| `PhysProof/Physics/QFT/FreeField/PoissonMinkowskiLocallyFinite.lean` | `b3f4d2c8c11b12a3e85adc5b317e0b942c5fc8bcc8469fadcdd4b20c593a7b6a` (18381 B) | `f45271f5cd215e2771c175f7553a69521bab5af132176a4244e09a61df39e785` (18384 B) | 11 |
| `PhysProof/Physics/QFT/FreeField/PoissonMinkowskiBoundedLaw.lean` | `312136cc06f43d093c90a3d7976db24a1595a7538fee1591567a3ebf4fae4ceb` (18294 B) | `adb29255254c0a0dc1be986649d1c6608002414a6ea22b9de3763fcf984787cb` (17828 B) | 14 |
| `PhysProof/Physics/QFT/FreeField/PoissonMinkowskiWindowLaw.lean` | `9a6f5bec654546069df0c7f51c23b5ff314e9dfdb84f4ee8b5e2093ccf37bdc6` (13787 B) | `f3e4083de644d4805081d640f7bf8ec6993ac44f031720744fb5716066bfaf31` (13788 B) | 12 |
| `PhysProof/Physics/QFT/FreeField/PoissonMinkowskiLorentzLaw.lean` | `0177846344922ee087f3f0628153d3d4a4b90ae708cadef6fd3f185ac4b04b82` (13785 B) | `d58c4cb5285d6a6b544775040a43025b487562078ae906bdaf6d377bdc10f353` (13639 B) | 12 |
| `PhysProof/Physics/QFT/FreeField/PoissonMinkowskiPoincareLaw.lean` | `79ae232ac2c3ac6a22652b3b3f603ec2978ecfc51a7d306af1e44715f2de46e0` (19477 B) | `4e56091fb9fca4fd460031e726246740c2a0f85d89e8ffa861fb0ca42f751947` (19266 B) | 22 |

Total `assert_pure_kernel` guards across all 6 Batch A modules: **80** (`0` `sorry`, `0` `axiom`).

## Validation Evidence
- **Command**:
  ```sh
  PHYSPROOF_AGENT="Gemini 4 Argon" PHYSPROOF_INVESTIGATION_ID="lean436-poisson-minkowski-a-2026-10-30" LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof.Physics.QFT.FreeField.PoissonMinkowskiPoincareLaw
  ```
- **Result**: `Build completed successfully (18289 jobs).` (`exit_code: 0`)
- **Retained Build Log**: `META/lean436-poisson-minkowski-a-2026-10-30/build-minkowski-a.log`
  - **SHA-256**: `61c9b20c43a2d638923173a8353f381a660c04d2caf3e1845fe0e5370f375cc6`
  - **Size**: `2093637` bytes

## Batch 2 Provenance Correction Note
In `META/lean436-poisson-spatial-batch2-2026-10-30/README.md` on commit `c668fe113b93ca5e9ce76af4242cb8f53d91c8b0`, two prose lines differed from `META/lean436-poisson-spatial-batch2-2026-10-30/build-receipt.json`:
- Line 7 listed `0016143d2df879a8d8e1a9d8d3540a575b0a2b86d64b90497fd90ee27b78c74a` instead of the authoritative Batch 1 log SHA-256 `e20e3ec8ba6138a3a850a6429a0f2dd4890b95513b43a28ced2aa8b94cc1076e` recorded in `META/lean436-poisson-spatial-2026-10-30/build-receipt.json` and `META/lean436-poisson-spatial-batch2-2026-10-30/build-receipt.json`.
- Line 43 listed `477,850` bytes instead of the committed `META/lean436-poisson-spatial-batch2-2026-10-30/build-batch2.log` size `472169` bytes (SHA-256 `ac9673570258adcc5ce5a5dea51bc88b4dadefee1d9fb37acaabfe708c96878f`) recorded in `META/lean436-poisson-spatial-batch2-2026-10-30/build-receipt.json`.
