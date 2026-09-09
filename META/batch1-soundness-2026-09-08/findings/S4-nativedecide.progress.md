# S4-nativedecide — progress

- [x] Read Interpreter.lean §6 (336-368) — the defence paragraph
- [x] Reproduce the divergence (probe 1): decide +kernel = some [1], native_decide = some [0], False closes
- [x] Toolchain note: v4.30.0-rc1 emits per-use `_native.native_decide.ax_N_M`, NOT Lean.ofReduceBool
- [x] Blast radius: 70 declarations with native_decide axioms (census 2026-09-08); 23 load-bearing on gapDetectorBitmap_correct / unary_bitmap_agree
- [x] Pointer-range measurement (probe 2): all BF programs stay in [0,13] -> no result is ACTUALLY WRONG
- [x] 8 of 23 contain conjuncts the fast evaluator cannot falsify (negative-cell reads)
- [x] it_from_bit at HEAD = exactly the trio (probe 3) -> capstone claim UNAFFECTED
- [x] Option A cost measured (probes 4,5): spec evaluator 1.1s / 1.1s / 2.8s; 3 native_decide sites over the spec = 7.6s whole file
- [x] 5 of the 23 close by plain kernel `decide` (probe 6), zero cost
- [x] Repair text validated verbatim (probe 8), pure kernel, incl. kernel-evaluable ByteArray copy
- [~] Kernel feasibility of the full bitmap chain (probe 7): slice 4 = 9.3s, slice 32 = 22.2s; full 256 running

## FINAL — 2026-09-08
- [x] Kernel brute force ruled out: slice 256 killed at 28:20 (exit 124)
- [x] Repair text fully validated (probes 8, 9), all pure kernel
- [x] Recommendation: OPTION A (drop both attributes) + land the kernel refutation + convert 5 free sites
- [x] .done written
