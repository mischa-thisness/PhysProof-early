# progress — refute-identify-I1-CHAINS
DONE:
- R-01 grep: finding's negative claims reproduce; cited locations check (offDiagOpB_indicator is :847 not table's :844).
- R-02 independent import walk: closure(BGU)=31, DOS/ST absent (reproduces); BOTH imports into BGU are cycle-free; no module has DOS+BGU; 7 physics targets have ST+BGU.
- R-03 placement constraint audit: only "BGU must not import StonesTheorem" exists (PLAN §2/§7, BGU header); nothing forbids BGU importing DOS.
- R-04 probe lensR_01 (verbatim re-run of identify/lensX_01): rc=0, both composites pure kernel.
- R-05 probe lensR_02 (imports ONLY BGU + DOS): A6 one-liner pure kernel; statement elaborates in BGU closure alone.
- R-06/R-07 probe lensR_03 (imports ONLY StonesTheorem + BGU): B12 Borel half pure kernel; B16 closes by ONE `exact` (spectralBorelPVM_proj is rfl) — "2 rewrites" overstated.
- Stone-port scratch (META/s913-stone-port/) grep: offDiagOpB used, spectralUnitaryOp never mentioned — B12 Borel half not already addressed.
NEXT: (none) — .done written; structured verdict returned.
