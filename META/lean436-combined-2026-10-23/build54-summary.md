# Lean 4.36 geometry and spectral followers

Four additional compatibility repairs preserve the declarations and model data. PlanarAtlasExamples adds explicit reflexivity for definitional conversion goals in its two clock derivatives and overlap derivative. NormedBaseGeometry unfolds pointwise multiplication. SpectralCorrelationDecay removes a tactic after a goal already closed. NormedBaseAtlas makes composition and local aliases explicit, retains the same transport and uniqueness theorems, and supplies definitional equality steps.

The targeted wrapper build52 passes 18,331 jobs in 43.762 seconds; build54 passes 18,163 jobs in 47.383 seconds. Both receipts record unchanged Lean sources, pins, wrapper and HEAD throughout their runs. These are cached local builds, not a fresh source certificate. Independent review c7f426058b2014a83600be304ce44ea4ebff47a6 covers the first three files (94 declaration headers and 64 guards); review 12c4c140b532475698a2277a2fc6878d0bd54d66 covers the atlas (72 headers and 43 guards). Both review commits are merged in this branch.

The preservation audit at the fixed migration base d51a094084613af61f0ade24dea61fe793e8312c now covers 269 changed Lean files. It remains a lexical check with the previously documented declaration-header and local-compatibility exceptions, not a semantic proof of equivalence.

Build51 and build53 preserve failed broad-frontier evidence. Their exposed geometry failures are repaired here; subsequently merged Wilson checkpoints address additional failures, but the complete broad build and full project build remain pending. Native Scan compilation and the fresh selected-source kernel certificate run separately. No canonical integration or publication is claimed.
