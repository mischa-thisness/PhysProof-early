"""Emits the Lean bracket theorems from certificate_gen (see its docstring)."""
import sys
sys.path.insert(0, sys.argv[1])
from certificate_gen import *
which = sys.argv[2]
def fmt(x): return dec(x, DS)
if which == 'main':
    rows, tot = lower_side('0.237', 9)
    d1 = (f"**Lower bracket, `1 < f(0.237)`.** The first nine terms (`k = 1, …, 9`) alone sum to at least\n"
          f"    `{fmt(tot)}`; every other term is positive and is dropped. Each term is bounded below through\n"
          f"    `√(k(k+2)) ≤ h_k` (a six-digit decimal, checked by squaring), `π < 3.141593` (`Real.pi_lt_d6`)\n"
          f"    and the Taylor lower bracket of `exp(−y/m)` raised to the `m`-th power (`le_punctureTerm_of_bounds`).")
    s, _ = lean_lower('one_lt_meissnerSum_0237', '0.237', 9, d1); print(s); print()
    rows, tot, (yr, r, t) = upper_side('0.238', 10)
    d2 = (f"**Upper bracket, `f(0.238) < 1`.** The first ten terms (`k = 1, …, 10`) sum to at most `{fmt(tot)}`;\n"
          f"    the tail `Σ_{{k ≥ 11}}` is at most `2 r¹¹ / (1 − r) ≤ {fmt(t)}` with `r = {fmt(r)} ≥ exp(−π · 0.238)`,\n"
          f"    using `√(k(k+2)) ≥ k`; the total is at most `{fmt(tot + t)}`. Each explicit term is bounded above\n"
          f"    through `√(k(k+2)) ≥ l_k`, `3.141592 < π` (`Real.pi_gt_d6`) and the Taylor upper bracket.")
    s, _, _ = lean_upper('meissnerSum_0238_lt_one', '0.238', 10, d2); print(s); print()
else:
    rows, tot = lower_side('0.2375', 13)
    d1 = (f"**Sharp lower bracket, `1 < f(0.2375)`.** Thirteen explicit terms (`k = 1, …, 13`) sum to at\n"
          f"    least `{fmt(tot)}`; the remaining terms are positive and dropped.")
    s, _ = lean_lower('one_lt_meissnerSum_02375', '0.2375', 13, d1); print(s); print()
    rows, tot, (yr, r, t) = upper_side('0.2376', 14)
    d2 = (f"**Sharp upper bracket, `f(0.2376) < 1`.** Fourteen explicit terms sum to at most `{fmt(tot)}`;\n"
          f"    the tail `Σ_{{k ≥ 15}}` is at most `2 r¹⁵ / (1 − r) ≤ {fmt(t)}` with `r = {fmt(r)} ≥ exp(−π · 0.2376)`;\n"
          f"    the total is at most `{fmt(tot + t)}`.")
    s, _, _ = lean_upper('meissnerSum_02376_lt_one', '0.2376', 14, d2); print(s); print()
