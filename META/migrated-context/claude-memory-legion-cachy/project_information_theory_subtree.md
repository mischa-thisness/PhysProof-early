---
name: project_information_theory_subtree
description: "s614 — new in-house classical Shannon info-theory subtree + \"Compression Is Intelligence, Compiled\" companion paper (3b1b Reinventing Entropy)"
metadata: 
  node_type: memory
  type: project
  originSessionId: ca271a08-8aa2-41ad-8649-46d266edd87a
---

**s614** — Compiled 3Blue1Brown's *Reinventing Entropy | Compression & Intelligence* (youtube l6DKRf-fAAM) into PhysProof. The video named a gap: the library had deep *algorithmic* info theory ([[project_diagonal_spectral_arc]]-adjacent: Kolmogorov K, Solomonoff prior, an already-proven Kraft inequality) and *quantum* entropy, but **zero classical Shannon entropy**. So we built it.

**New subtree `PhysProof/Foundations/InformationTheory/` (all genuine, sorry-free, axiom-clean, assert_pure_kernel-guarded):**
- `ShannonEntropy.lean` — `FinDist` carrier; `H = ∑ negMulLog pᵢ`; `H_eq_expected_surprisal`, `H_nonneg`, `H_le_log_card` (Jensen via `Real.concaveOn_negMulLog` + `ConcaveOn.le_map_sum`, uniform weights), `uniform_maximizes_entropy`; `Hb` (bits = H/log2).
- `CrossEntropyKL.lean` — `crossEntropy`, in-house discrete `klDivD`; `klDivD_nonneg` (**Gibbs**, via `Real.log_le_sub_one_of_pos` pointwise — Mathlib's `KullbackLeibler` is MEASURE-THEORETIC only, no discrete Fintype KL); `crossEntropy_eq_H_add_kl`, `gibbs_inequality`.
- `SourceCoding.lean` — **complete noiseless coding theorem H≤L<H+1**: achievability `source_coding_theorem` (Shannon code `⌈-logb 2 p⌉₊`) + converse `entropy_le_expected_length` (no Kraft-admissible code beats H, via klDivD_nonneg on induced sub-dist qᵢ=2^{-ℓᵢ}/Z).

**Lean gotchas (verified s614):** `Real.logb` lives in `Mathlib.Analysis.SpecialFunctions.Log.Base` (NOT `.Logb` — that import fails). `Real.logb_nonpos` and the logb-iff lemmas take the base hyp `(1<b)` as FIRST explicit arg (they're in a `variable (hb : 1 < b)` section). `Real.rpow_logb` takes `(b_pos : 0<b) (b_ne_one : b≠1) (hx : 0<x)`. `rpow_le_rpow_of_exponent_le (1≤x)(y≤z)`. `Nat.le_ceil`/`Nat.ceil_lt_add_one (0≤a)`. **Converse-proof trick:** prove `L·log2 = crossEntropy(p,q) − log Z` staying in NATURAL log (avoids logb gymnastics), then Gibbs + `log Z ≤ 0`. The whole subtree built fast because every Mathlib lemma was grepped/verified BEFORE writing (File 1 rushed = 4 errors; Files 2-3 + the 40-line converse = first/second try). See heartbeat 337.

**Companion paper "Compression Is Intelligence, Compiled"** — LIVE at `/compression-intelligence`. Anchor `Foundations/Metatheory/CompressionIntelligence.lean`: 8 `EntropyClaim` → 5 `ClaimDisposition` register-sort (4 provenInHouse · 1 trueIdentityModelingClaim · 1 statedCorrespondence · 1 empiricallyCorrelated · 1 permanentGap); the 4 provenInHouse claims are RESTATED as typechecking `example`s citing the genuine theorems (not just docstrings). 3 permanent honest-gap sorrys (`compression_is_not_understanding`, `optimal_compressor_unrealizable` cites `K_not_computable`, `loss_minimization_is_not_agency`) shaped non-vacuously à la [[project_chiang_reply]]/HonestGaps. Inverts the Chiang reply: high-proven-content, not concessions. Grant himself hedges the slogan ("safer claim: math of compression is bizarrely relevant to AI"). Deploy: `bundle-compression-intelligence-paper.js` (manual, NOT auto-wired into make deploy — confirms [[feedback_deploy_vs_push]]) → `dashboard/src/assets/` → index.js import + 2 route blocks. Transcript via `youtube-transcript-api` (venv; PEP 668 blocks system pip) — caption track IS the audio transcribed.

**Shared-index AXLE trap (s614):** a CONCURRENT session ([[project_axle_integration]]) staged `axle.py`/`scripts/axle-*`/`Makefile`/`.gitignore`/`.env.example`/META doc into the SHARED index. My `git add <my files>` layered on top; `git diff --cached --stat` revealed 7 foreign files → `git restore --staged` them before each commit. ALWAYS check cached diff (reinforces [[project_concurrent_committer_main]]). Did NOT push (no upstream on s614 branch + concurrent committer) — left to lifecycle.

## Former index line (preserved verbatim at the s646 trim)

- [project_information_theory_subtree.md](project_information_theory_subtree.md) — **s614** — new in-house classical Shannon info-theory subtree `Foundations/InformationTheory/` (ShannonEntropy/CrossEntropyKL/SourceCoding; complete noiseless coding theorem H≤L<H+1, axiom-clean) + "Compression Is Intelligence, Compiled" companion paper (LIVE /compression-intelligence) compiling 3b1b's *Reinventing Entropy*. Mathlib KL is measure-theoretic only→discrete Gibbs built fresh; logb-lemma base-hyp gotchas; converse-proof natural-log trick; shared-index AXLE trap
