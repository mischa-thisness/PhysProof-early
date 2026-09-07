# Lean modules recovered from the live dashboard, 2026-09-07

**These files are not part of the build.** They are a byte-for-byte copy of
eight `.lean` modules that the live dashboard serves and this repository does
not have, pulled from `https://physproof.thisness.us/api/file?path=…` during
the 2026-09-07 dashboard audit. They sit under `META/` deliberately: nothing
here is imported, compiled, scanned, or counted.

## Why they exist here

The dashboard is being published from a clone that neither `main` nor `origin`
contains:

| Surface | Stamp | git ref it names | In this repo? |
|---|---|---|---|
| `/api/state` data sync | 2026-09-05T15:57Z | `7d09e3b72` | no |
| `/api/decl-index` + code deploy | 2026-09-06T15:31Z | `2bfbb6d2b` | no |

`git cat-file -t` fails on both, `git fetch origin` does not produce them, and
`git log --all -S'extractable_denominator_unmeasurable'` finds nothing. The
declaration index that tree deployed carries 430 files against this tree's 421.

The divergence runs both ways, which is why it is a merge and not a fast-forward:

- **That tree has, this one lacks:** the eight modules copied here (5,605 lines).
- **This tree has, that one lacks:** s902's spectral deletions (commit
  `5089961c6`). Its `SpectralTheorem.lean` is 2,399 lines and still contains
  `tendsto_product_tfc` and `integralBounded_inner_diag_eq_integral`; this
  tree's is 2,254 lines and does not.

That last point is also why the live headline reads 657 while this tree
supports 656 — the two numbers are each correct for their own tree.

## What was copied

| File | Lines | Declarations (per the live decl-index) |
|---|---|---|
| `PhysProof/Foundations/Interpretability/ClockRepresentation.lean` | 408 | 13 |
| `PhysProof/Foundations/Interpretability/HiddenSymmetry.lean` | 390 | 11 |
| `PhysProof/Foundations/Interpretability/ModularitySignature.lean` | 429 | 10 |
| `PhysProof/Foundations/Interpretability/ParetoMDL.lean` | 505 | 36 |
| `PhysProof/Foundations/Interpretability/StarvationBound.lean` | 479 | 27 |
| `PhysProof/Foundations/Interpretability/VerificationAsymmetry.lean` | 432 | 10 |
| `PhysProof/Foundations/Metatheory/TegmarkIPAM.lean` | 1031 | 44 |
| `PhysProof/Validation/VericodingTest.lean` | 1931 | 99 |

Together they compile Max Tegmark's IPAM 2026 interpretability lecture into 25
classified claims, and carry three `permanent-by-design` sorrys
(`asymptotic_internal_transparency_open`, `extractable_denominator_unmeasurable`,
`deploy_tools_not_minds_is_ought`) which appear in the live sorry count and not
in this tree's.

Each file ends on its own `end PhysProof.…` namespace closure, so the copies
are complete rather than truncated.

## Why this is a copy and not a merge

Merging eight modules of someone else's unreviewed work into the library is not
an audit's call to make, and neither is the reverse: re-syncing the dashboard
from this tree would delete all eight from the only place they are currently
visible. The audit did neither. This directory exists so the work is durable in
git rather than living solely in Cloudflare KV, where a redeploy from either
side could evict it.

**To reconcile properly**, find the machine holding `2bfbb6d2b` (the Remote
Control / cloud sessions are the likely candidates), push it to `origin`, and
merge there — where both sides' history is visible and the spectral deletions
and these modules can be resolved against each other. Recovering from these
copies should be the fallback, not the plan: they carry no history.
